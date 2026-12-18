"""ABO/Rh safety net for blood requests.

This is only a *block* on clearly unsafe pairings. It never replaces the
laboratory cross-match, which blood bank staff must record before issue.
"""

BLOOD_GROUPS = ("O-", "O+", "A-", "A+", "B-", "B+", "AB-", "AB+")

# recipient -> donor red-cell groups that are ABO/Rh compatible
_RED_CELL_DONORS = {
    "O-": {"O-"},
    "O+": {"O-", "O+"},
    "A-": {"O-", "A-"},
    "A+": {"O-", "O+", "A-", "A+"},
    "B-": {"O-", "B-"},
    "B+": {"O-", "O+", "B-", "B+"},
    "AB-": {"O-", "A-", "B-", "AB-"},
    "AB+": set(BLOOD_GROUPS),
}

# recipient ABO -> donor ABO whose plasma is acceptable (Rh is ignored)
_PLASMA_DONORS = {
    "O": {"O", "A", "B", "AB"},
    "A": {"A", "AB"},
    "B": {"B", "AB"},
    "AB": {"AB"},
}


def _abo(group):
    return group.rstrip("+-")


def component_kind(component):
    name = (component or "").lower()
    if "plasma" in name:
        return "plasma"
    if "platelet" in name or "cryo" in name:
        return "other"
    return "red_cell"


def is_clearly_incompatible(recipient_group, donor_group, component):
    """True when the pairing is an ABO/Rh mismatch we can detect automatically."""
    kind = component_kind(component)
    if kind == "red_cell":
        return donor_group not in _RED_CELL_DONORS[recipient_group]
    if kind == "plasma":
        return _abo(donor_group) not in _PLASMA_DONORS[_abo(recipient_group)]
    return False
