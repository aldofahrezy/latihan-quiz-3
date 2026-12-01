from rest_framework import serializers

from .models import Inspection


class InspectionSummarySerializer(serializers.ModelSerializer):
    class Meta:
        model = Inspection
        fields = ["id", "station", "condition", "bottle_count"]


class InspectionSerializer(InspectionSummarySerializer):
    class Meta(InspectionSummarySerializer.Meta):
        fields = [*InspectionSummarySerializer.Meta.fields, "note"]
