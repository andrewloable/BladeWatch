package net.bladewatch.app.storage;

import static org.junit.Assert.assertEquals;

import org.junit.Test;

/** BladeWatch-di3g.4: a category shrinks when the internal disk is short of free space. */
public class StorageManagerFreeFloorTest {

    @Test
    public void plentyOfFreeSpace_targetUnchanged() {
        assertEquals(500, StorageManager.targetWithFreeFloor(500, 400, 5000, 1000));
    }

    @Test
    public void belowFloor_targetShrinksByShortfall() {
        assertEquals(100, StorageManager.targetWithFreeFloor(500, 400, 700, 1000));
    }

    @Test
    public void farBelowFloor_targetIsZeroNotNegative() {
        assertEquals(0, StorageManager.targetWithFreeFloor(500, 400, 100, 1000));
    }

    @Test
    public void belowFloor_neverRaisesTarget() {
        assertEquals(50, StorageManager.targetWithFreeFloor(50, 400, 900, 1000));
    }
}
