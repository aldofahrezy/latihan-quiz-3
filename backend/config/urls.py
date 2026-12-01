from django.urls import path

from inspections.views import InspectionCollection, InspectionDetail

urlpatterns = [
    path("api/inspections/", InspectionCollection.as_view()),
    path("api/inspections/<int:pk>/", InspectionDetail.as_view()),
]
