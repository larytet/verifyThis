def my_max(xs):
    """Return the largest element of xs, or None if xs is empty."""
    best = None
    for x in xs:
        if best is None or x > best:
            best = x
    return best
