package io.github.thezupzup.linthra

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

// #85: the device-wide library read only the track out of MediaStore's
// packed TRACK value, so multi-disc albums lost their disc order.
class MediaStoreTrackTest {
    @Test
    fun splitsDiscFromTrack() {
        assertEquals(3, MediaStoreTrack.track(2003))
        assertEquals(2, MediaStoreTrack.disc(2003))
        assertEquals(12, MediaStoreTrack.track(1012))
        assertEquals(1, MediaStoreTrack.disc(1012))
    }

    @Test
    fun aBareTrackHasNoDisc() {
        assertEquals(7, MediaStoreTrack.track(7))
        assertNull(MediaStoreTrack.disc(7))
    }

    @Test
    fun missingOrMalformedValuesAreNull() {
        assertNull(MediaStoreTrack.track(0))
        assertNull(MediaStoreTrack.disc(0))
        assertNull(MediaStoreTrack.track(-1003))
        assertNull(MediaStoreTrack.disc(-1003))
        // A disc with no track number keeps its disc.
        assertNull(MediaStoreTrack.track(2000))
        assertEquals(2, MediaStoreTrack.disc(2000))
    }
}
