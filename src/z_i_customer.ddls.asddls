@AbapCatalog.sqlViewName: 'ZICUSTOMER'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface Client'
@AbapCatalog.preserveKey: true
define root view Z_I_Customer
  as select from ztab_customer
  composition [0..*] of Z_I_Address as _Address
{
  key client_uuid,
  
  @UI.lineItem: [{ position: 10, label: 'Client ID' }]
  @UI.identification: [{ position: 10, label: 'Client ID' }]
  @UI.selectionField: [{ position: 10 }]
  client_id,
  
  @UI.lineItem: [{ position: 20, label: 'Nom' }]
  @UI.identification: [{ position: 20, label: 'Nom' }]
  @UI.selectionField: [{ position: 20 }]
  nom,
  
  @UI.lineItem: [{ position: 30, label: 'Email' }]
  @UI.identification: [{ position: 30, label: 'Email' }]
  email,
  
  
 //   cast(local_last_changed_at as timestampl) as local_last_changed_at,
  
  _Address
}
