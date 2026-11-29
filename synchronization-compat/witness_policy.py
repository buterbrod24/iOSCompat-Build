"""Offline classification of Swift 5.7.2 installCommonValueWitnesses.
Names describe possible replaced entries, not observed pointer identities.
"""
REQUIRED = ('initializeBufferWithCopyOfBuffer', 'destroy', 'initializeWithCopy', 'assignWithCopy', 'initializeWithTake', 'assignWithTake', 'getEnumTagSinglePayload', 'storeEnumTagSinglePayload')
SPECIALIZED = frozenset((n, n-1) for n in (1, 2, 4, 8, 16, 32, 64))

def replacement_policy(size, alignment_mask, extra_inhabitants, pod, bitwise_takable):
    if size < 0 or alignment_mask not in (0,1,3,7,15,31,63,127,255) or extra_inhabitants < 0:
        raise ValueError('invalid layout')
    if pod:
        if not extra_inhabitants and (size, alignment_mask) in SPECIALIZED:
            return 'specialized_pod', REQUIRED
        return 'generic_pod', REQUIRED[:6]
    if bitwise_takable:
        return 'take_only', ('initializeWithTake',)
    return 'preserve', ()
