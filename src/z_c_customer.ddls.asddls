@EndUserText.label: 'Projection Customer'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@UI: {
  headerInfo: {
    typeName: 'Customer',
    typeNamePlural: 'Customers',
    title: { type: #STANDARD, value: 'nom' }
  }
}
define root view entity Z_C_Customer
  as projection on Z_I_Customer
{
  @UI.facet: [ 
    { 
      id: 'GeneralInfo',
      purpose: #STANDARD,
      type: #IDENTIFICATION_REFERENCE,
      label: 'General Information',
      position: 10
    },
    {
      id: 'Address',
      purpose: #STANDARD,
      type: #LINEITEM_REFERENCE,
      label: 'Addresses',
      position: 20,
      targetElement: '_Address'
    }
  ]

  key client_uuid,
  
  @UI.lineItem: [{ position: 10, label: 'Client ID' }]
  @UI.identification: [{ position: 10, label: 'Client ID' }]
  @UI.selectionField: [{ position: 10 }]
  @EndUserText.label: 'Client ID'
  client_id,
  
  @UI.lineItem: [{ position: 20, label: 'Nom' }]
  @UI.identification: [{ position: 20, label: 'Nom' }]
  @UI.selectionField: [{ position: 20 }]
  @EndUserText.label: 'Nom'
  nom,
  
  @UI.lineItem: [{ position: 30, label: 'Email' }]
  @UI.identification: [{ position: 30, label: 'Email' }]
  @EndUserText.label: 'Email'
  email,
  
  
  _Address : redirected to composition child Z_C_Address
}
