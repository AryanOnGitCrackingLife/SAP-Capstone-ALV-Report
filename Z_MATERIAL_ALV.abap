*&---------------------------------------------------------------------*
*& Report  Z_MATERIAL_ALV
*& Description: Custom ALV Report for Material Master Data
*&---------------------------------------------------------------------*
REPORT Z_MATERIAL_ALV.

*--- Tables Declaration
TABLES: mara, makt.

*--- Type Pools for ALV
TYPE-POOLS: slis.

*--- Internal Table and Work Area Declaration
TYPES: BEGIN OF ty_material,
         matnr TYPE mara-matnr,  " Material Number
         mtart TYPE mara-mtart,  " Material Type
         matkl TYPE mara-matkl,  " Material Group
         meins TYPE mara-meins,  " Base Unit of Measure
         maktx TYPE makt-maktx,  " Material Description
       END OF ty_material.

DATA: it_material TYPE TABLE OF ty_material,
      wa_material TYPE ty_material.

*--- ALV Data Declarations
DATA: it_fieldcat TYPE slis_t_fieldcat_alv,
      wa_fieldcat TYPE slis_fieldcat_alv.

*--- Selection Screen
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE text-001.
SELECT-OPTIONS: s_matnr FOR mara-matnr. " Select by Material Number
SELECTION-SCREEN END OF BLOCK b1.

*--- Start of Selection
START-OF-SELECTION.
  PERFORM get_data.
  PERFORM build_fieldcat.
  PERFORM display_alv.

*&---------------------------------------------------------------------*
*&      Form  get_data
*&---------------------------------------------------------------------*
FORM get_data.
  SELECT a~matnr a~mtart a~matkl a~meins b~maktx
    INTO TABLE it_material
    FROM mara AS a
    INNER JOIN makt AS b ON a~matnr = b~matnr
    WHERE a~matnr IN s_matnr
      AND b~spras = sy-langu.
  
  IF sy-subrc <> 0.
    MESSAGE 'No data found for the given selection criteria.' TYPE 'I'.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  build_fieldcat
*&---------------------------------------------------------------------*
FORM build_fieldcat.
  wa_fieldcat-fieldname = 'MATNR'.
  wa_fieldcat-seltext_m = 'Material Number'.
  APPEND wa_fieldcat TO it_fieldcat.
  CLEAR wa_fieldcat.

  wa_fieldcat-fieldname = 'MAKTX'.
  wa_fieldcat-seltext_m = 'Description'.
  APPEND wa_fieldcat TO it_fieldcat.
  CLEAR wa_fieldcat.

  wa_fieldcat-fieldname = 'MTART'.
  wa_fieldcat-seltext_m = 'Material Type'.
  APPEND wa_fieldcat TO it_fieldcat.
  CLEAR wa_fieldcat.

  wa_fieldcat-fieldname = 'MATKL'.
  wa_fieldcat-seltext_m = 'Material Group'.
  APPEND wa_fieldcat TO it_fieldcat.
  CLEAR wa_fieldcat.

  wa_fieldcat-fieldname = 'MEINS'.
  wa_fieldcat-seltext_m = 'Base Unit'.
  APPEND wa_fieldcat TO it_fieldcat.
  CLEAR wa_fieldcat.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  display_alv
*&---------------------------------------------------------------------*
FORM display_alv.
  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      it_fieldcat   = it_fieldcat
    TABLES
      t_outtab      = it_material
    EXCEPTIONS
      program_error = 1
      OTHERS        = 2.
ENDFORM.