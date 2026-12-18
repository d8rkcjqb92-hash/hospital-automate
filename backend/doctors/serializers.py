from rest_framework import serializers
from .models import Doctor


class DoctorSerializer(serializers.ModelSerializer):
    class Meta:
        model = Doctor
        fields = [
            "id",
            "hospital",
            "user",
            "name",
            "specialization",
            "registration_number",
            "qualification",
            "email",
            "phone",
            "department",
            "experience",
            "availability",
            "status",
            "slot_capacity",
            "registration_council",
            "registration_verified_at",
            "registration_verified_by",
            "created_at",
        ]
        # Set only by POST doctors/{id}/verify-registration/ (hospital Admin).
        read_only_fields = ["id", "created_at", "registration_council", "registration_verified_at",
                            "registration_verified_by"]

    def validate_hospital(self, value):
        user = self.context["request"].user
        from users.permissions import get_user_hospital_ids
        hospital_ids = get_user_hospital_ids(user)
        if value.id not in hospital_ids:
            raise serializers.ValidationError("You can only create doctors in your authorized hospitals.")
        return value

    def validate(self, attrs):
        """A linked login must be an active Doctor member of the same hospital."""
        from users.models import StaffRole
        from users.staff_links import link_profile_login

        attrs = super().validate(attrs)
        return link_profile_login(attrs, self.instance, StaffRole.DOCTOR, "doctor_profiles")
