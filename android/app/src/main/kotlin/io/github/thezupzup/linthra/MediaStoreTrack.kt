package io.github.thezupzup.linthra

/**
 * MediaStore's TRACK column packs the disc into the thousands: track 3 of
 * disc 2 is stored as 2003. A file without a disc tag stores the bare track
 * number, so its disc reads as null, like a single-disc album from the folder
 * scan.
 */
internal object MediaStoreTrack {
    fun track(raw: Int): Int? = (raw % 1000).takeIf { raw > 0 && it > 0 }

    fun disc(raw: Int): Int? = (raw / 1000).takeIf { raw > 0 && it > 0 }
}
