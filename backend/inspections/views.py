from rest_framework import generics

from .models import Inspection
from .serializers import InspectionSerializer, InspectionSummarySerializer


class InspectionCollection(generics.ListCreateAPIView):
    queryset = Inspection.objects.order_by("-id")

    def get_serializer_class(self):
        if self.request.method == "GET":
            return InspectionSummarySerializer
        return InspectionSerializer


class InspectionDetail(generics.RetrieveAPIView):
    queryset = Inspection.objects.all()
    serializer_class = InspectionSerializer
