from django.dispatch import receiver
from django.db.models.signals import post_save
from .models import CustomUser, UserProfile, Wallet, Order
@receiver(post_save, sender=CustomUser)
def create_user_profile_and_wallet(sender, instance, created, **kwargs):
    if created:
        print(f"--- Signal: New user '{instance.username}' created.")
        try:
            UserProfile.objects.create(user=instance)
            print(f"--- Signal: UserProfile CREATED successfully.")
        except Exception as e:
            print(f"!!! Signal ERROR on UserProfile creation: {e}")
        try:
            print(f"--- Signal: Attempting to create Wallet...")
            Wallet.objects.create(user=instance)
            print(f"--- Signal: Wallet CREATED successfully.")
        except Exception as e:
            print(f"!!! Signal ERROR on Wallet creation: {e}")

@receiver(post_save, sender=Order)
def handle_order_cancellation_refund(sender, instance, **kwargs):
    if 'update_fields' in kwargs and kwargs['update_fields'] is not None and 'status' not in kwargs['update_fields']:
        return
    if instance.status == 'CANCELLED':
        if not hasattr(instance, '_refund_processed'):
            try:
                instance.customer.wallet.deposit(instance.total_amount)
                instance._refund_processed = True
                print(f"Refund of {instance.total_amount} processed for order {instance.id}")
            except Exception as e:
                print(f"ERROR processing refund for order {instance.id}: {e}")
