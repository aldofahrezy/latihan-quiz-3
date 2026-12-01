from django.core.validators import MaxValueValidator
from django.db import models


class Inspection(models.Model):
    class Condition(models.TextChoices):
        READY = "ready", "Siap dipakai"
        CHECK = "check", "Perlu dicek"

    station = models.CharField(max_length=60)
    condition = models.CharField(max_length=5, choices=Condition.choices)
    bottle_count = models.PositiveIntegerField(validators=[MaxValueValidator(250)])
    note = models.CharField(max_length=140, blank=True)
