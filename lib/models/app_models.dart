import 'package:material_ui/material_ui.dart';

enum OrderStage {
  pickupScheduled('Pickup Scheduled', Icons.schedule_rounded, 0.14),
  pickedUp('Picked Up', Icons.local_shipping_rounded, 0.28),
  intakeWeighed('Weighed & Tagged', Icons.scale_rounded, 0.42),
  washing('Washing', Icons.local_laundry_service_rounded, 0.58),
  drying('Drying', Icons.air_rounded, 0.74),
  folding('Folding & QC', Icons.checkroom_rounded, 0.86),
  outForDelivery('Out for Delivery', Icons.delivery_dining_rounded, 0.94),
  delivered('Delivered', Icons.check_circle_rounded, 1.0);

  const OrderStage(this.label, this.icon, this.progress);
  final String label;
  final IconData icon;
  final double progress;
}

class LaundryServiceOption {
  const LaundryServiceOption({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.pricePerUnit,
    required this.unitLabel,
    required this.turnaround,
    required this.icon,
    this.badge,
    this.isExpress = false,
  });

  final String id;
  final String name;
  final String subtitle;
  final double pricePerUnit;
  final String unitLabel;
  final String turnaround;
  final IconData icon;
  final String? badge;
  final bool isExpress;
}

class CarePreference {
  const CarePreference({
    required this.detergent,
    required this.waterTemp,
    required this.dryerHeat,
    required this.foldStyle,
    required this.fabricSoftener,
    required this.hypoallergenic,
    required this.stainNotes,
    required this.taggedStains,
  });

  final String detergent;
  final String waterTemp;
  final String dryerHeat;
  final String foldStyle;
  final bool fabricSoftener;
  final bool hypoallergenic;
  final String stainNotes;
  final List<String> taggedStains;

  CarePreference copyWith({
    String? detergent,
    String? waterTemp,
    String? dryerHeat,
    String? foldStyle,
    bool? fabricSoftener,
    bool? hypoallergenic,
    String? stainNotes,
    List<String>? taggedStains,
  }) {
    return CarePreference(
      detergent: detergent ?? this.detergent,
      waterTemp: waterTemp ?? this.waterTemp,
      dryerHeat: dryerHeat ?? this.dryerHeat,
      foldStyle: foldStyle ?? this.foldStyle,
      fabricSoftener: fabricSoftener ?? this.fabricSoftener,
      hypoallergenic: hypoallergenic ?? this.hypoallergenic,
      stainNotes: stainNotes ?? this.stainNotes,
      taggedStains: taggedStains ?? this.taggedStains,
    );
  }
}

class LaundryOrder {
  const LaundryOrder({
    required this.id,
    required this.bagTag,
    required this.customerName,
    required this.serviceName,
    required this.weightLbs,
    required this.totalPrice,
    required this.stage,
    required this.pickupWindow,
    required this.deliveryEta,
    required this.addressLabel,
    required this.driverName,
    required this.machineId,
    required this.createdDate,
    this.isExpress = false,
    this.careNote = '',
    this.paymentMethod = 'gcash',
    this.rating,
    this.driverTip = 0,
  });

  final String id;
  final String bagTag;
  final String customerName;
  final String serviceName;
  final double weightLbs;
  final double totalPrice;
  final OrderStage stage;
  final String pickupWindow;
  final String deliveryEta;
  final String addressLabel;
  final String driverName;
  final String machineId;
  final String createdDate;
  final bool isExpress;
  final String careNote;
  final String paymentMethod;
  final int? rating;
  final double driverTip;

  String get cleanId => id.replaceFirst('#', '');

  LaundryOrder copyWith({
    OrderStage? stage,
    String? machineId,
    String? deliveryEta,
    String? paymentMethod,
    int? rating,
    double? driverTip,
    double? weightLbs,
  }) {
    return LaundryOrder(
      id: id,
      bagTag: bagTag,
      customerName: customerName,
      serviceName: serviceName,
      weightLbs: weightLbs ?? this.weightLbs,
      totalPrice: totalPrice,
      stage: stage ?? this.stage,
      pickupWindow: pickupWindow,
      deliveryEta: deliveryEta ?? this.deliveryEta,
      addressLabel: addressLabel,
      driverName: driverName,
      machineId: machineId ?? this.machineId,
      createdDate: createdDate,
      isExpress: isExpress,
      careNote: careNote,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      rating: rating ?? this.rating,
      driverTip: driverTip ?? this.driverTip,
    );
  }
}

class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.street,
    required this.unitNotes,
    required this.deliveryPin,
    required this.isDefault,
  });

  final String id;
  final String label;
  final String street;
  final String unitNotes;
  final String deliveryPin;
  final bool isDefault;

  SavedAddress copyWith({
    String? label,
    String? street,
    String? unitNotes,
    String? deliveryPin,
    bool? isDefault,
  }) {
    return SavedAddress(
      id: id,
      label: label ?? this.label,
      street: street ?? this.street,
      unitNotes: unitNotes ?? this.unitNotes,
      deliveryPin: deliveryPin ?? this.deliveryPin,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}

class BankAccountInfo {
  const BankAccountInfo({
    required this.bankName,
    required this.accountHolder,
    required this.routingNumber,
    required this.accountLast4,
    required this.accountType,
    required this.verified,
  });

  final String bankName;
  final String accountHolder;
  final String routingNumber;
  final String accountLast4;
  final String accountType;
  final bool verified;

  BankAccountInfo copyWith({
    String? bankName,
    String? accountHolder,
    String? routingNumber,
    String? accountLast4,
    String? accountType,
    bool? verified,
  }) {
    return BankAccountInfo(
      bankName: bankName ?? this.bankName,
      accountHolder: accountHolder ?? this.accountHolder,
      routingNumber: routingNumber ?? this.routingNumber,
      accountLast4: accountLast4 ?? this.accountLast4,
      accountType: accountType ?? this.accountType,
      verified: verified ?? this.verified,
    );
  }
}

class PromoVoucher {
  const PromoVoucher({
    required this.code,
    required this.title,
    required this.description,
    required this.discountAmount,
    required this.minOrder,
    required this.expiresLabel,
    this.isPercent = false,
  });

  final String code;
  final String title;
  final String description;
  final double discountAmount;
  final double minOrder;
  final String expiresLabel;
  final bool isPercent;
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderRole, // 'customer' | 'driver' | 'support'
    required this.senderName,
    required this.text,
    required this.timestamp,
  });

  final String id;
  final String senderRole;
  final String senderName;
  final String text;
  final String timestamp;
}

class DriverRouteStop {
  const DriverRouteStop({
    required this.id,
    required this.orderId,
    required this.bagTag,
    required this.type, // 'Pickup' | 'Delivery'
    required this.customerName,
    required this.address,
    required this.window,
    required this.distanceMiles,
    required this.bagsCount,
    required this.notes,
    required this.completed,
    this.isExpress = false,
  });

  final String id;
  final String orderId;
  final String bagTag;
  final String type;
  final String customerName;
  final String address;
  final String window;
  final double distanceMiles;
  final int bagsCount;
  final String notes;
  final bool completed;
  final bool isExpress;

  DriverRouteStop copyWith({bool? completed}) {
    return DriverRouteStop(
      id: id,
      orderId: orderId,
      bagTag: bagTag,
      type: type,
      customerName: customerName,
      address: address,
      window: window,
      distanceMiles: distanceMiles,
      bagsCount: bagsCount,
      notes: notes,
      completed: completed ?? this.completed,
      isExpress: isExpress,
    );
  }
}

enum MachineStatus {
  available('Available'),
  running('Running'),
  finishingSoon('Finishing Soon'),
  maintenance('Maintenance');

  const MachineStatus(this.label);
  final String label;
}

class LaundryMachine {
  const LaundryMachine({
    required this.id,
    required this.type, // 'Washer' | 'Dryer'
    required this.capacityLbs,
    required this.status,
    required this.minutesRemaining,
    required this.cycleName,
    required this.assignedOrderId,
    required this.tempLabel,
  });

  final String id;
  final String type;
  final int capacityLbs;
  final MachineStatus status;
  final int minutesRemaining;
  final String cycleName;
  final String? assignedOrderId;
  final String tempLabel;

  LaundryMachine copyWith({
    MachineStatus? status,
    int? minutesRemaining,
    String? cycleName,
    String? assignedOrderId,
    bool clearOrder = false,
  }) {
    return LaundryMachine(
      id: id,
      type: type,
      capacityLbs: capacityLbs,
      status: status ?? this.status,
      minutesRemaining: minutesRemaining ?? this.minutesRemaining,
      cycleName: cycleName ?? this.cycleName,
      assignedOrderId:
          clearOrder ? null : (assignedOrderId ?? this.assignedOrderId),
      tempLabel: tempLabel,
    );
  }
}

class WeeklyPlanConfig {
  const WeeklyPlanConfig({
    required this.active,
    required this.planName,
    required this.cadence,
    required this.pickupDay,
    required this.pickupWindow,
    required this.bagsPerWeek,
    required this.monthlyPrice,
    required this.nextPickupLabel,
  });

  final bool active;
  final String planName;
  final String cadence;
  final String pickupDay;
  final String pickupWindow;
  final int bagsPerWeek;
  final double monthlyPrice;
  final String nextPickupLabel;

  WeeklyPlanConfig copyWith({
    bool? active,
    String? planName,
    String? cadence,
    String? pickupDay,
    String? pickupWindow,
    int? bagsPerWeek,
    double? monthlyPrice,
    String? nextPickupLabel,
  }) {
    return WeeklyPlanConfig(
      active: active ?? this.active,
      planName: planName ?? this.planName,
      cadence: cadence ?? this.cadence,
      pickupDay: pickupDay ?? this.pickupDay,
      pickupWindow: pickupWindow ?? this.pickupWindow,
      bagsPerWeek: bagsPerWeek ?? this.bagsPerWeek,
      monthlyPrice: monthlyPrice ?? this.monthlyPrice,
      nextPickupLabel: nextPickupLabel ?? this.nextPickupLabel,
    );
  }
}

class IncidentReport {
  const IncidentReport({
    required this.id,
    required this.category,
    required this.orderId,
    required this.description,
    required this.severity,
    required this.timestamp,
    required this.status,
  });

  final String id;
  final String category;
  final String orderId;
  final String description;
  final String severity;
  final String timestamp;
  final String status;
}

class UserProfile {
  const UserProfile({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.memberTier,
    required this.loyaltyPoints,
    this.vehicleInfo = '',
    this.licensePlate = '',
    this.driverRating = 4.96,
    this.completedTrips = 842,
  });

  final String fullName;
  final String email;
  final String phone;
  final String memberTier;
  final int loyaltyPoints;
  final String vehicleInfo;
  final String licensePlate;
  final double driverRating;
  final int completedTrips;

  UserProfile copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? memberTier,
    int? loyaltyPoints,
    String? vehicleInfo,
    String? licensePlate,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      memberTier: memberTier ?? this.memberTier,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
      vehicleInfo: vehicleInfo ?? this.vehicleInfo,
      licensePlate: licensePlate ?? this.licensePlate,
      driverRating: driverRating,
      completedTrips: completedTrips,
    );
  }
}
