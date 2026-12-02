// Midpoint used by binary search; callers guarantee 0 <= lo <= hi.
int mid_buggy(int lo, int hi) { return (lo + hi) / 2; }
int mid_fixed(int lo, int hi) { return lo + (hi - lo) / 2; }
