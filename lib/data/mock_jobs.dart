import '../models/job.dart';
import '../models/vendor.dart';
import '../models/customer_contact.dart';
import '../models/property_details.dart';

List<Job> getMockJobs() {
  return [
    Job(
      serviceOrderNumber: '92560',
      issueTitle: 'Garbage Disposal Not Working',
      address: '1847 Elm St',
      unitNumber: '4',
      issueCategory: 'Plumbing',
      issueDescription: 'Tenant reports garbage disposal makes humming noise but does not work. May need reset or replacement.',
      jobType: 'Repair',
      maintenanceLimit: 500,
      startedAt: DateTime.now().subtract(const Duration(hours: 1)),
      vendor: Vendor(
        name: 'Sunset Property Management',
        address: '123 Main St, Suite 400',
        phone: '(555) 234-5678',
      ),
      customerContacts: [
        CustomerContact(
          name: 'Maria Garcia',
          phone: '(555) 987-6543',
          role: 'Tenant',
          isPrimary: true,
        ),
      ],
      propertyDetails: PropertyDetails(
        address: '1847 Elm St',
        unitNumber: '4',
        propertyType: 'Apartment',
        maintenanceLimit: 500,
        accessCode: '1234',
        isOccupied: true,
      ),
    ),
    Job(
      serviceOrderNumber: '92561',
      issueTitle: 'Leaky Faucet in Kitchen',
      address: '2301 Oak Ave',
      unitNumber: '12',
      issueCategory: 'Plumbing',
      issueDescription: 'Kitchen sink faucet drips constantly. Tenant mentions it has gotten worse over the past week.',
      jobType: 'Routine',
      maintenanceLimit: 350,
      vendor: Vendor(
        name: 'Horizon Realty Group',
        address: '456 Center Blvd',
        phone: '(555) 345-6789',
      ),
      customerContacts: [
        CustomerContact(
          name: 'John Smith',
          phone: '(555) 111-2222',
          role: 'Tenant',
          isPrimary: true,
        ),
        CustomerContact(
          name: 'Property Manager',
          phone: '(555) 345-6789',
          role: 'Manager',
        ),
      ],
      propertyDetails: PropertyDetails(
        address: '2301 Oak Ave',
        unitNumber: '12',
        propertyType: 'Condo',
        maintenanceLimit: 350,
        gateCode: '5678',
        isOccupied: true,
      ),
    ),
    Job(
      serviceOrderNumber: '92562',
      issueTitle: 'Front Door Won\'t Lock',
      address: '445 Pine Rd',
      unitNumber: '8',
      issueCategory: 'Locksmith',
      issueDescription: 'Front door deadbolt is not engaging properly. Security concern - please prioritize.',
      jobType: 'Emergency',
      maintenanceLimit: 400,
      vendor: Vendor(
        name: 'Metro Property Services',
        phone: '(555) 456-7890',
      ),
      customerContacts: [
        CustomerContact(
          name: 'Emily Chen',
          phone: '(555) 333-4444',
          role: 'Tenant',
          isPrimary: true,
        ),
      ],
      propertyDetails: PropertyDetails(
        address: '445 Pine Rd',
        unitNumber: '8',
        propertyType: 'Townhouse',
        maintenanceLimit: 400,
        isOccupied: true,
      ),
    ),
    Job(
      serviceOrderNumber: '92563',
      issueTitle: 'Toilet Running Constantly',
      address: '892 Maple Dr',
      unitNumber: '2',
      issueCategory: 'Plumbing',
      issueDescription: 'Master bathroom toilet runs continuously. Tenant has tried jiggling the handle with no success.',
      jobType: 'Routine',
      maintenanceLimit: 300,
      vendor: Vendor(
        name: 'Sunset Property Management',
        address: '123 Main St, Suite 400',
        phone: '(555) 234-5678',
      ),
      customerContacts: [
        CustomerContact(
          name: 'Robert Johnson',
          phone: '(555) 555-6666',
          role: 'Tenant',
          isPrimary: true,
        ),
      ],
      propertyDetails: PropertyDetails(
        address: '892 Maple Dr',
        unitNumber: '2',
        propertyType: 'Single Family',
        maintenanceLimit: 300,
        accessCode: '9999',
        isOccupied: true,
      ),
    ),
  ];
}
