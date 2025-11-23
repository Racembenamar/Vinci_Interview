CLASS lhc_Customer DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE Customer.

    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE Customer.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE Customer.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK Customer.

    METHODS read FOR READ
      IMPORTING keys FOR READ Customer RESULT result.

    METHODS cba_ADDRESS FOR MODIFY
      IMPORTING entities_cba FOR CREATE Customer\_ADDRESS.

    METHODS rba_ADDRESS FOR READ
      IMPORTING keys_rba FOR READ Customer\_ADDRESS FULL result_requested RESULT result LINK association_links.

ENDCLASS.

CLASS lhc_Customer IMPLEMENTATION.

  METHOD create.
    DATA: lt_customer TYPE TABLE OF ztab_customer.
    DATA: ls_customer TYPE ztab_customer.

    LOOP AT entities INTO DATA(entity).
      ls_customer-client_id   = entity-client_id.
      ls_customer-nom         = entity-nom.
      ls_customer-email       = entity-email.

      TRY.
          ls_customer-client_uuid = cl_system_uuid=>create_uuid_x16_static( ).
        CATCH cx_uuid_error.
      ENDTRY.

      ls_customer-local_last_changed_at = utclong_current( ).

      INSERT ls_customer INTO TABLE lt_customer.

      APPEND VALUE #( %cid = entity-%cid
                      client_uuid = ls_customer-client_uuid ) TO mapped-customer.
    ENDLOOP.

    IF lt_customer IS NOT INITIAL.
      INSERT ztab_customer FROM TABLE @lt_customer.
    ENDIF.
  ENDMETHOD.

  METHOD delete.
    LOOP AT keys INTO DATA(key).
      DELETE FROM ztab_customer WHERE client_uuid = @key-client_uuid.
      IF sy-subrc <> 0.
        APPEND VALUE #( client_uuid = key-client_uuid ) TO failed-customer.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD update.
    LOOP AT entities INTO DATA(entity).
      SELECT SINGLE * FROM ztab_customer WHERE client_uuid = @entity-client_uuid INTO @DATA(ls_customer).
      IF sy-subrc = 0.
        IF entity-%control-nom = if_abap_behv=>mk-on.
          ls_customer-nom = entity-nom.
        ENDIF.
        IF entity-%control-email = if_abap_behv=>mk-on.
          ls_customer-email = entity-email.
        ENDIF.
        IF entity-%control-client_id = if_abap_behv=>mk-on.
          ls_customer-client_id = entity-client_id.
        ENDIF.

        ls_customer-local_last_changed_at = utclong_current( ).
        UPDATE ztab_customer FROM @ls_customer.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD read.
    LOOP AT keys INTO DATA(key).
      SELECT SINGLE * FROM ztab_customer WHERE client_uuid = @key-client_uuid INTO @DATA(ls_customer).
      IF sy-subrc = 0.
        INSERT VALUE #(
            client_uuid = ls_customer-client_uuid
            client_id   = ls_customer-client_id
            nom         = ls_customer-nom
            email       = ls_customer-email
          ) INTO TABLE result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD cba_ADDRESS.
    DATA: lt_address TYPE TABLE OF ztab_address.
    DATA: ls_address TYPE ztab_address.

    LOOP AT entities_cba INTO DATA(entity_cba).
      LOOP AT entity_cba-%target INTO DATA(entity).
        ls_address-rue = entity-rue.
        ls_address-ville = entity-ville.
        ls_address-client_uuid = entity_cba-client_uuid.

        TRY.
            ls_address-address_uuid = cl_system_uuid=>create_uuid_x16_static( ).
          CATCH cx_uuid_error.
        ENDTRY.

        ls_address-local_last_changed_at = utclong_current( ).

        INSERT ls_address INTO TABLE lt_address.

        APPEND VALUE #( %cid = entity-%cid
                        address_uuid = ls_address-address_uuid ) TO mapped-address.
      ENDLOOP.
    ENDLOOP.

    IF lt_address IS NOT INITIAL.
      INSERT ztab_address FROM TABLE @lt_address.
    ENDIF.
  ENDMETHOD.

  METHOD rba_ADDRESS.
    LOOP AT keys_rba INTO DATA(key_rba).
      SELECT * FROM ztab_address WHERE client_uuid = @key_rba-client_uuid INTO TABLE @DATA(lt_address).

      IF sy-subrc = 0.
        LOOP AT lt_address INTO DATA(ls_address).
          INSERT VALUE #( source-client_uuid = key_rba-client_uuid
                          target-address_uuid = ls_address-address_uuid ) INTO TABLE association_links.

          IF result_requested = abap_true.
            INSERT VALUE #(
              address_uuid = ls_address-address_uuid
              client_uuid = ls_address-client_uuid
              rue = ls_address-rue
              ville = ls_address-ville
            ) INTO TABLE result.
          ENDIF.
        ENDLOOP.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_Address DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE Address.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE Address.

    METHODS read FOR READ
      IMPORTING keys FOR READ Address RESULT result.

    METHODS rba_CUSTOMER FOR READ
      IMPORTING keys_rba FOR READ Address\_CUSTOMER FULL result_requested RESULT result LINK association_links.

ENDCLASS.

CLASS lhc_Address IMPLEMENTATION.

  METHOD delete.
    LOOP AT keys INTO DATA(key).
      DELETE FROM ztab_address WHERE address_uuid = @key-address_uuid.
    ENDLOOP.
  ENDMETHOD.

  METHOD update.
    LOOP AT entities INTO DATA(entity).
      SELECT SINGLE * FROM ztab_address WHERE address_uuid = @entity-address_uuid INTO @DATA(ls_address).
      IF sy-subrc = 0.
        IF entity-%control-rue = if_abap_behv=>mk-on.
          ls_address-rue = entity-rue.
        ENDIF.
        IF entity-%control-ville = if_abap_behv=>mk-on.
          ls_address-ville = entity-ville.
        ENDIF.

        ls_address-local_last_changed_at = utclong_current( ).
        UPDATE ztab_address FROM @ls_address.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD read.
    LOOP AT keys INTO DATA(key).
      SELECT SINGLE * FROM ztab_address WHERE address_uuid = @key-address_uuid INTO @DATA(ls_address).
      IF sy-subrc = 0.
        INSERT VALUE #(
            address_uuid = ls_address-address_uuid
            client_uuid = ls_address-client_uuid
            rue = ls_address-rue
            ville = ls_address-ville
          ) INTO TABLE result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD rba_CUSTOMER.
    LOOP AT keys_rba INTO DATA(key_rba).
      SELECT SINGLE * FROM ztab_address WHERE address_uuid = @key_rba-address_uuid INTO @DATA(ls_address).

      IF sy-subrc = 0.
        SELECT SINGLE * FROM ztab_customer WHERE client_uuid = @ls_address-client_uuid INTO @DATA(ls_customer).

        IF sy-subrc = 0.
          INSERT VALUE #( source-address_uuid = key_rba-address_uuid
                          target-client_uuid = ls_customer-client_uuid ) INTO TABLE association_links.

          IF result_requested = abap_true.
            INSERT VALUE #(
              client_uuid = ls_customer-client_uuid
              client_id   = ls_customer-client_id
              nom         = ls_customer-nom
              email       = ls_customer-email
            ) INTO TABLE result.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_Z_I_Customer DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS check_before_save REDEFINITION.

    METHODS finalize          REDEFINITION.

    METHODS save              REDEFINITION.

ENDCLASS.

CLASS lsc_Z_I_Customer IMPLEMENTATION.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD finalize.
  ENDMETHOD.

  METHOD save.
  ENDMETHOD.

ENDCLASS.
