class DecoderSpec < DemonPig::Test
  
  def decode_polyline(junk, precision = 6)
    i = 0
    lat = 0
    lng = 0
    coordinates = []
    shift = 0
    result = 0
    byte = 0x20
    latitude_change = (10 ** precision).to_f
    longitude_change = (10 ** precision).to_f
    factor = (10 ** precision).to_f

    while i < junk.length
      byte = 0x20

      shift = 0
      result = 0
      while byte >= 0x20
        byte = junk[i].ord - 63
        
        result |= (byte & 0x1f) << shift
        shift += 5
        i += 1

      end

      lat += ((result & 1) > 0 ? ~(result >> 1) : (result >> 1))
      shift = 0
      result = 0

      byte = 0x20
      while byte >= 0x20
        byte = junk[i].ord - 63
    
        result |= (byte & 0x1f) << shift
        shift += 5
        i += 1
      end

      lng += ((result & 1) > 0 ? ~(result >> 1) : (result >> 1))

      coordinates.push([lat.to_f / factor, lng.to_f / factor])
    end

    coordinates
  end

  test "what the hell?" do
    str = "m}igkAzlmk}C^yXn@aa@`@qUF{C{Ke@}Ka@sSu@}CKaDKuRm@WAeMi@cHUkW_AmMe@iBw@_Aa@iDmHPgN_DpEaGvI_DtEiD~E_DzDkArAyA`BeDbDwDdDyDtC_C`BgElCkG`DgEjBeE`BiEpAyElAsE|@uEn@wGh@gEHgAB_EBeJMiYo@mDIwOWyL]oHWkJ]}EQJ{ELoFV_LB_ANeHf@gYVyMVcMJwFJ}FBy@HwDn@y]T{LDiB@eALiGF{CB_AFoDBiA^sS@e@FmDd@}VJiFFqD@q@JiFRiLJqFRaMNiIJqFHmEJgFJiEJcHb@qNbAuk@`Amj@NyHVuNLcGP_K|@ge@JkF\\cQJiGv@g]XyNVuLX_OBw@T{Kh@k\\DaBNsJHsEXyPh@yV\\qPZsNFkD@a@JwH\\yQPoIz@ec@BkBD{AD_B`@yQZcNBkANiGJ_FLoEJaFRiIwFr@kQxBkBT{\\jBs\\jBoDRiKf@sTdAsAFoKf@eFT}Jf@gNn@wCDoFHwHQsFO{BGsGOqJq@eXmBeDUu`@qCgWoBuDYqJk@iP}@eJkDme@wCaJgAwG}@k]kCmi@aE{OgAwLDiLhBcKzD}J|FsHbHoGlJsEbJ}BvGgBpHg@lC}BlM{DwA{@c@gAk@wEuCaAm@_K}GkP}KsGoEwEaDkB{AoBoBe@k@o@y@yG}JeFgIoDeFmD{DqFyEsCwBaEeCoDeBmFuBgEeAqh@cJ}MoCaM_D{h@qOoHwHa]}GeJ}AkNcCqSkA{Ny@sRe@qo@CsZQgh@eAs@AkPuAkk@eMiDw@qJuBPuIJ}FPmKBsATmMn@_^fAio@NmPHwJHsMj@sw@V_PBeBJuGJiH@gA\\wTf@}]~@ym@NiKJ}GDaDH_GJqFD}BLuB\\sF@gC`@aTL}KFyF^gXXmZJsK@aBFyF@iAH}HJ{GBiAPwK\\eTv@sd@r@kb@VePPsKx@me@XkQHeFz@ce@L_HBcE@cIOcMUiMEaBUaJeGr@iALsQtBcEd@{C\\cI~@sKlAyBVmJjAwC\\oEf@kCZsBT_CViFj@yBVyFn@cGhAkNhCyCf@oOdCqSpDgDl@uCf@qCf@iF|@kKhB_TrDaBZmARaAN{I`Bc^pG}B`@SDmEt@{LtBwB^yCf@YFyCf@oCd@yNbCiCb@gGbAiDj@i@yGi@_Hw@}Jc@iFUoCkEug@?s@AcEJqCJcBr@i^lAkp@DeCBgBbA_l@t@_i@BcBqACsT|CSyBiA{M"
    p decode_polyline(str)
  end
end