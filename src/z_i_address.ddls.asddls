@AbapCatalog.sqlViewName: 'ZIADDRESS'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface Address'
@AbapCatalog.preserveKey: true

define view Z_I_Address
  as select from ztab_address
  association to parent Z_I_Customer as _Customer on $projection.client_uuid = _Customer.client_uuid
{
  key address_uuid,
  client_uuid,
  
  @UI.lineItem: [{ position: 10, label: 'Rue' }]
  @UI.identification: [{ position: 10, label: 'Rue' }]
  rue,
  
  @UI.lineItem: [{ position: 20, label: 'Ville' }]
  @UI.identification: [{ position: 20, label: 'Ville' }]
  ville,
  _Customer
}
