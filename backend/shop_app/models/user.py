from django.contrib.auth.models import AbstractUser
from django.db import models
from django.core.validators import RegexValidator

class CustomUser(AbstractUser):
    phone_number = models.CharField(
    max_length=10,
    validators=[
            RegexValidator(
                regex=r'^9\d{9}$',
    )])
    first_name = models.CharField(max_length=200)
    last_name = models.CharField(max_length=200)

    def __str__(self):
        return self.username


class UserProfile(models.Model):
    user = models.OneToOneField('CustomUser', on_delete=models.CASCADE, related_name='profile')
    address = models.TextField(blank=True, null=True)

    def __str__(self):
        return self.user.username
