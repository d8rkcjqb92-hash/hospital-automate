from django.db import models


class BloodInventory(models.Model):
    hospital = models.ForeignKey(
        "hospital.Hospital",
        on_delete=models.CASCADE,
        related_name="blood_inventory"
    )
    blood_group = models.CharField(max_length=5)
    component = models.CharField(max_length=50)
    units = models.PositiveIntegerField(default=0)
    expiry_date = models.DateField(null=True, blank=True)

    def __str__(self):
        return f"{self.hospital.name} - {self.blood_group} - {self.component}"

    class Meta:
        constraints = [
            models.UniqueConstraint(
                fields=["hospital", "blood_group", "component"],
                name="unique_hospital_blood_component"
            )
        ]
        ordering = ["blood_group", "component"]


class BloodRequest(models.Model):
    STATUS_CHOICES = [
        ("Requested", "Requested"),
        ("Approved", "Approved"),
        ("Issued", "Issued"),
        ("Rejected", "Rejected"),
        ("Cancelled", "Cancelled"),
    ]

    CROSSMATCH_CHOICES = [
        ("Compatible", "Compatible"),
        ("Incompatible", "Incompatible"),
    ]

    hospital = models.ForeignKey(
        "hospital.Hospital",
        on_delete=models.CASCADE,
        related_name="blood_requests"
    )
    patient = models.ForeignKey(
        "patients.Patient",
        on_delete=models.CASCADE,
        related_name="blood_requests"
    )
    blood_group = models.CharField(max_length=5)
    component = models.CharField(max_length=50)
    units = models.PositiveIntegerField(default=1)
    status = models.CharField(max_length=30, choices=STATUS_CHOICES, default="Requested")
    requested_by = models.ForeignKey(
        "doctors.Doctor",
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="blood_requests"
    )
    approved_by = models.ForeignKey(
        "doctors.Doctor",
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="approved_blood_requests"
    )
    indication = models.TextField(
        blank=True,
        help_text="Clinical reason for the transfusion (required for new requests).",
    )
    recipient_blood_group = models.CharField(max_length=5, blank=True)
    crossmatch_result = models.CharField(
        max_length=20, choices=CROSSMATCH_CHOICES, blank=True,
        help_text="Recorded by blood bank staff; issue is blocked unless Compatible.",
    )
    compatibility_notes = models.TextField(blank=True)
    compatibility_verified_by = models.ForeignKey(
        "auth.User",
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="verified_blood_requests",
    )
    compatibility_verified_at = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    def __str__(self):
        return f"{self.patient.name} - {self.blood_group} {self.component} x{self.units}"

    class Meta:
        ordering = ["-created_at"]


class BloodTransaction(models.Model):
    TRANSACTION_TYPES = [
        ("Receive", "Receive"),
        ("Issue", "Issue"),
        ("Return", "Return"),
        ("Expiry", "Expiry"),
        ("Adjustment", "Adjustment"),
    ]

    hospital = models.ForeignKey(
        "hospital.Hospital",
        on_delete=models.CASCADE,
        related_name="blood_transactions"
    )
    request = models.ForeignKey(
        BloodRequest,
        on_delete=models.CASCADE,
        null=True,
        blank=True,
        related_name="transactions"
    )
    inventory = models.ForeignKey(
        BloodInventory,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="transactions"
    )
    transaction_type = models.CharField(max_length=30, choices=TRANSACTION_TYPES)
    units = models.PositiveIntegerField()
    performed_by = models.ForeignKey(
        "auth.User",
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="blood_transactions"
    )
    # Receive rows only: donor/transfusion-transmissible-infection screening outcome.
    screening_status = models.CharField(max_length=20, blank=True)
    screening_notes = models.TextField(blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    remarks = models.TextField(blank=True)

    def __str__(self):
        return f"{self.transaction_type} - {self.units} units - {self.request}"

    class Meta:
        ordering = ["-created_at"]