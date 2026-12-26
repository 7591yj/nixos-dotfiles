let
  updateUrl = "https://clients2.google.com/service/update2/crx";
  ids = {
    proton-pass = "ghmbeldphafepmbegfdlkpapadhbakde";
    refined-github = "hlepfoohegkhhmjieoechaddaejaokhf";
    return-youtube-dislike = "gebbhagfogifgggkldgodflihgfeippi";
    df-tube-new = "kchgllkpfcggmdaoopkhlkbcokngahlg";
  };
in
map (id: "${id};${updateUrl}") (builtins.attrValues ids)
