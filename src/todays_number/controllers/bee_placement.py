import math
import random

# --- AYARLAR ---
FLOWER_CENTER_X = 340
FLOWER_CENTER_Y = 290
FLOWER_RADIUS_X = 180
FLOWER_RADIUS_Y = 135
BEE_MIN_DISTANCE = 70
BEE_OFFSET = 40


def calculate_new_bee_position(existing_x, existing_y):
    """
    Çiçek üzerindeki mevcut arıların koordinatlarını alıp,
    üst üste binmeyecek ve dışa taşmayacak yeni bir koordinat üretir.
    """
    best_x = None
    best_y = None
    max_min_dist = -1

    for _ in range(2000):
        r_factor = math.sqrt(random.random())
        angle = random.random() * 2 * math.pi

        target_x = FLOWER_CENTER_X + (r_factor * FLOWER_RADIUS_X) * math.cos(angle) - BEE_OFFSET
        target_y = FLOWER_CENTER_Y + (r_factor * FLOWER_RADIUS_Y) * math.sin(angle) - BEE_OFFSET

        if not existing_x:
            return [target_x, target_y]

        min_dist_to_any = 99999
        for ex, ey in zip(existing_x, existing_y):
            dist = math.hypot(target_x - ex, target_y - ey)
            if dist < min_dist_to_any:
                min_dist_to_any = dist

        if min_dist_to_any >= BEE_MIN_DISTANCE:
            return [target_x, target_y]

        if min_dist_to_any > max_min_dist:
            max_min_dist = min_dist_to_any
            best_x = target_x
            best_y = target_y

    return [best_x, best_y]
