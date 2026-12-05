<?xml version="1.0" encoding="UTF-8"?>
<!--
  patrologia-to-cllg.xsl - Patrologia Latina TEI -> the CLLG TEI profile (schema/cllg-tei.rng + cllg-tei.sch.xml of the Fabliaux
  corpus), for the texts that the profile rejects as they are.  Identity transform plus the few elements the profile does not know.
  Same conventions as fabliaux-to-cllg.xsl:

    emph                     -> hi[@rend='emph']
    choice(sic, corr)        -> the content of corr only (OCR corrections of this corpus: the original reading is dropped)
    other non-profile elements are listed below, each with its rule.

  Apart from the dropped OCR originals (sic), text is never lost: every rule re-tags or re-parents.
-->
<xsl:stylesheet version="3.0"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns="http://www.tei-c.org/ns/1.0"
    exclude-result-prefixes="xs tei">

  <xsl:output method="xml" encoding="UTF-8" indent="no"/>
  <xsl:mode on-no-match="shallow-copy"/>

  <xsl:template match="tei:emph">
    <hi rend="emph"><xsl:apply-templates select="@* except @rend | node()"/></hi>
  </xsl:template>

  <!-- OCR corrections: only the correction is kept, the original reading is dropped -->
  <xsl:template match="tei:choice[tei:sic and tei:corr]">
    <xsl:apply-templates select="tei:corr/node()"/>
  </xsl:template>


  <!-- the profile has no table: a table is a list of rows, a row an item of cells (seg) -->
  <xsl:template match="tei:table">
    <list type="table"><xsl:apply-templates select="@xml:id | node()"/></list>
  </xsl:template>
  <xsl:template match="tei:row">
    <item><xsl:apply-templates select="@xml:id | node()"/></item>
  </xsl:template>
  <xsl:template match="tei:cell">
    <seg type="cell"><xsl:apply-templates select="@xml:id | @n | node()"/></seg>
  </xsl:template>

  <!-- a cell is a phrase-level seg: paragraphs inside a cell are unwrapped (a blank keeps them apart) -->
  <xsl:template match="tei:cell/tei:p">
    <xsl:apply-templates select="node()"/>
    <xsl:if test="following-sibling::tei:p"><xsl:text> </xsl:text></xsl:if>
  </xsl:template>

  <!-- apparatus and citations of the source: kept as typed seg -->
  <xsl:template match="tei:app"><seg type="app"><xsl:apply-templates select="@xml:id | node()"/></seg></xsl:template>
  <xsl:template match="tei:rdg"><seg type="rdg"><xsl:apply-templates select="@xml:id | @n | node()"/></seg></xsl:template>
  <xsl:template match="tei:cit"><seg type="cit"><xsl:apply-templates select="@xml:id | node()"/></seg></xsl:template>
  <!-- sentences are unwrapped -->
  <xsl:template match="tei:s"><xsl:apply-templates select="node()"/></xsl:template>
</xsl:stylesheet>
