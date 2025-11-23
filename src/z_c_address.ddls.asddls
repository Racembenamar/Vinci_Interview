@EndUserText.label: 'Projection Address'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@UI: {
  headerInfo: {
    typeName: 'Address',
    typeNamePlural: 'Addresses',
    title: { type: #STANDARD, value: 'rue' }
  }
}
define view entity Z_C_Address
  as projection on Z_I_Address
{
  @UI.facet: [ { id:              'Address',
                 purpose:         #STANDARD,
                 type:            #IDENTIFICATION_REFERENCE,
                 label:           'Address',
                 position:        10 } ]
  key address_uuid,
  client_uuid,
  
  @UI.lineItem: [{ position: 10, label: 'Rue' }]
  @UI.identification: [{ position: 10, label: 'Rue' }]
  @EndUserText.label: 'Rue'
  rue,
  
  @UI.lineItem: [{ position: 20, label: 'Ville' }]
  @UI.identification: [{ position: 20, label: 'Ville' }]
  @EndUserText.label: 'Ville'
  ville,
  
  _Customer : redirected to parent Z_C_Customer
}
