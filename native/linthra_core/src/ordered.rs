//! Sets and maps that keep insertion order, as Dart's default `Set` and
//! `Map` (`LinkedHashSet`, `LinkedHashMap`) do: a key added again keeps its
//! place, a removed one leaves a gap the rest close over. For state Dart
//! persisted in its own order (see `favorites`).

use std::collections::HashMap;
use std::hash::Hash;

#[derive(Debug, Clone)]
pub struct OrdMap<K, V> {
    slots: Vec<Option<(K, V)>>,
    index: HashMap<K, usize>,
}

impl<K: Eq + Hash + Clone, V> Default for OrdMap<K, V> {
    fn default() -> Self {
        OrdMap {
            slots: Vec::new(),
            index: HashMap::new(),
        }
    }
}

impl<K: Eq + Hash + Clone, V> OrdMap<K, V> {
    pub fn len(&self) -> usize {
        self.index.len()
    }

    pub fn is_empty(&self) -> bool {
        self.index.is_empty()
    }

    pub fn get(&self, key: &K) -> Option<&V> {
        let i = *self.index.get(key)?;
        self.slots.get(i)?.as_ref().map(|(_, v)| v)
    }

    pub fn contains_key(&self, key: &K) -> bool {
        self.index.contains_key(key)
    }

    /// Sets `key` to `value`: in its place when it is there, else last.
    pub fn insert(&mut self, key: K, value: V) {
        if let Some(&i) = self.index.get(&key) {
            if let Some(Some((_, v))) = self.slots.get_mut(i) {
                *v = value;
                return;
            }
        }
        self.index.insert(key.clone(), self.slots.len());
        self.slots.push(Some((key, value)));
    }

    pub fn remove(&mut self, key: &K) -> Option<V> {
        let i = self.index.remove(key)?;
        let taken = self.slots.get_mut(i)?.take().map(|(_, v)| v);
        if self.slots.len() > 32 && self.slots.len() > 2 * self.index.len() {
            self.compact();
        }
        taken
    }

    fn compact(&mut self) {
        self.slots.retain(Option::is_some);
        for (i, slot) in self.slots.iter().enumerate() {
            if let Some((k, _)) = slot {
                self.index.insert(k.clone(), i);
            }
        }
    }

    pub fn iter(&self) -> impl Iterator<Item = (&K, &V)> {
        self.slots.iter().flatten().map(|(k, v)| (k, v))
    }

    pub fn keys(&self) -> impl Iterator<Item = &K> {
        self.iter().map(|(k, _)| k)
    }

    /// Keeps the entries `keep` says to, in their order.
    pub fn retain(&mut self, mut keep: impl FnMut(&K, &V) -> bool) {
        for slot in &mut self.slots {
            if let Some((k, v)) = slot {
                if !keep(k, v) {
                    self.index.remove(k);
                    *slot = None;
                }
            }
        }
        self.compact();
    }
}

impl<K: Eq + Hash + Clone, V> FromIterator<(K, V)> for OrdMap<K, V> {
    fn from_iter<I: IntoIterator<Item = (K, V)>>(iter: I) -> Self {
        let mut map = OrdMap::default();
        for (k, v) in iter {
            map.insert(k, v);
        }
        map
    }
}

/// A set in insertion order.
#[derive(Debug, Clone)]
pub struct OrdSet<K>(OrdMap<K, ()>);

impl<K: Eq + Hash + Clone> Default for OrdSet<K> {
    fn default() -> Self {
        OrdSet(OrdMap::default())
    }
}

impl<K: Eq + Hash + Clone> OrdSet<K> {
    pub fn len(&self) -> usize {
        self.0.len()
    }

    pub fn is_empty(&self) -> bool {
        self.0.is_empty()
    }

    pub fn contains(&self, key: &K) -> bool {
        self.0.contains_key(key)
    }

    /// Adds `key` last, unless it is there already.
    pub fn insert(&mut self, key: K) {
        if !self.contains(&key) {
            self.0.insert(key, ());
        }
    }

    pub fn remove(&mut self, key: &K) {
        self.0.remove(key);
    }

    pub fn iter(&self) -> impl Iterator<Item = &K> {
        self.0.keys()
    }

    /// The same members, whatever the order.
    pub fn same_members(&self, other: &OrdSet<K>) -> bool {
        self.len() == other.len() && other.iter().all(|k| self.contains(k))
    }
}

impl<K: Eq + Hash + Clone> FromIterator<K> for OrdSet<K> {
    fn from_iter<I: IntoIterator<Item = K>>(iter: I) -> Self {
        let mut set = OrdSet::default();
        for k in iter {
            set.insert(k);
        }
        set
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn order_is_dart_s() {
        let mut m: OrdMap<&str, i32> = OrdMap::default();
        m.insert("a", 1);
        m.insert("b", 2);
        m.insert("a", 3);
        m.remove(&"b");
        m.insert("b", 4);
        assert_eq!(
            m.iter().map(|(k, v)| (*k, *v)).collect::<Vec<_>>(),
            vec![("a", 3), ("b", 4)]
        );
        let mut s: OrdSet<i32> = (0..100).collect();
        for i in 0..90 {
            s.remove(&i);
        }
        s.insert(95);
        s.insert(5);
        assert_eq!(
            s.iter().copied().collect::<Vec<_>>(),
            vec![90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 5]
        );
        let mut r: OrdMap<i32, i32> = (0..10).map(|i| (i, i)).collect();
        r.retain(|k, _| k % 3 == 0);
        r.insert(1, 1);
        assert_eq!(r.keys().copied().collect::<Vec<_>>(), vec![0, 3, 6, 9, 1]);
        assert_eq!(r.get(&6), Some(&6));
    }
}
