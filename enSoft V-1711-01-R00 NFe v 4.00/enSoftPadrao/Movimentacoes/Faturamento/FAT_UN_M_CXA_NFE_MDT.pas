unit FAT_UN_M_CXA_NFE_MDT;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, ACBrNFe,pcnConversao,ACBrUtil, Vcl.OleCtrls, SHDocVw,
  cxGraphics, cxLookAndFeels, cxLookAndFeelPainters, Vcl.Menus, cxButtons,
  Vcl.StdCtrls, Vcl.ImgList, System.Actions, Vcl.ActnList, Vcl.Grids,
  vcl.wwdbigrd, vcl.wwdbgrid, Vcl.ExtCtrls, Data.DB, vcl.wwdatsrc, Vcl.Mask,
  JvExMask, JvToolEdit;

type
  TFAT_FM_M_CXA_NFE_MDT = class(TForm)
    pnlTop: TPanel;
    pnlPrincipal: TPanel;
    pnlDados: TPanel;
    Label1: TLabel;
    MemoDados: TMemo;
    btnCorrecao: TButton;
    btnSair: TButton;
    acBotoes: TActionList;
    acAdiciona: TAction;
    acAlterar: TAction;
    acExcluir: TAction;
    acGravar: TAction;
    acCancelar: TAction;
    acImprime: TAction;
    acSair: TAction;
    acRefresh: TAction;
    imgBotoesInativo: TImageList;
    imgBotoesAtivoVe: TImageList;
    imgBotoesAtivoAz: TImageList;
    imgBotoesAtivo: TImageList;
    ImgPequena: TImageList;
    ImgPequenaAz: TImageList;
    ImgPequenaVe: TImageList;
    dso: TwwDataSource;
    dsoIte: TwwDataSource;
    Label3: TLabel;
    Memo1: TMemo;
    Memo2: TMemo;
    procedure btnCorrecaoClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnPesquisaClick(Sender: TObject);
    procedure btnSairClick(Sender: TObject);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    procedure cbbFiltroChange(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    procedure LoadXML(RetWS: String; MyWebBrowser: TWebBrowser);
    var
      NFE: TACBrNFe;
  end;

var
  FAT_FM_M_CXA_NFE_MDT: TFAT_FM_M_CXA_NFE_MDT;


implementation

{$R *.dfm}

uses uDmGeral;

procedure TFAT_FM_M_CXA_NFE_MDT.btnCorrecaoClick(Sender: TObject);
var
  Chave, idLote, CNPJ, Titulo, Justificativa: string;
  AtpEvento: TpcnTpEvento;
begin

  AtpEvento := teManifDestDesconhecimento;

  Titulo := 'Manifestação Destinatario - ' + StringReplace(TpEventoToDescStr(AtpEvento),'ManifDest','',[rfReplaceAll]);

  Chave:='';
  if not(InputQuery(Titulo, 'Chave da NF-e', Chave)) then
     exit;
  Chave := Trim(OnlyNumber(Chave));
  idLote := '1';
  if not(InputQuery(Titulo, 'Numero do Lote de envio do Evento', idLote)) then
     exit;
  CNPJ := '';
  if not(InputQuery(Titulo, 'CNPJ ou CPF do autor do Evento', CNPJ)) then
     exit;

  Justificativa := 'justificativa tem que ter no minimo 15 caracteres';
  if AtpEvento in [teManifDestOperNaoRealizada, teManifDestDesconhecimento] then
  begin
  if not(InputQuery(Titulo, 'Justificativa', Justificativa)) then
     exit;
  end;

  ACBrNFe1.EventoNFe.Evento.Clear;

  with ACBrNFe1.EventoNFe.Evento.New do
  begin
    {
     Como os Eventos de Manifestação do Destinatário são enviados para o
     Ambiente Nacional, o código informado em cOrgao deve ser sempre 91
    }
    InfEvento.cOrgao   := 91;
    infEvento.chNFe    := Chave;
    infEvento.CNPJ     := CNPJ; // CNPJ/CPF do Destinatário da Mercadoria
    infEvento.dhEvento := now;
    {
     Tipos de Eventos de Manifestação do Destinatário:
       teManifDestConfirmacao      = Confirmação da Operação
       teManifDestCiencia          = Ciência da Operação
       teManifDestDesconhecimento  = Desconhecimento da Operação
       teManifDestOperNaoRealizada = Operação Não Realizada
    }
    infEvento.tpEvento := AtpEvento;

    {
     Se o tipo for: teManifDestOperNaoRealizada, é obrigatório informar a justificativa
     Se o tipo for: teManifDestDesconhecimento, é opcional informar a justificativa
    }
    InfEvento.detEvento.xJust := Justificativa;
  end;

  ACBrNFe1.EnviarEvento(StrToInt(idLote));

  MemoResp.Lines.Text := ACBrNFe1.WebServices.EnvEvento.RetWS;
  memoRespWS.Lines.Text := ACBrNFe1.WebServices.EnvEvento.RetornoWS;

  LoadXML(ACBrNFe1.WebServices.EnvEvento.RetornoWS, WBResposta);

  MemoDados.Lines.Add('');
  MemoDados.Lines.Add('Retorno do Evento');
  MemoDados.Lines.Add('');
  MemoDados.Lines.Add('Id.........: ' + ACBrNFe1.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.Id);
  MemoDados.Lines.Add('tpAmb......: ' + TpAmbToStr(ACBrNFe1.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.TpAmb));
  MemoDados.Lines.Add('verAplic...: ' + ACBrNFe1.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.verAplic);
  MemoDados.Lines.Add('cOrgao.....: ' + IntToStr(ACBrNFe1.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.cOrgao));
  MemoDados.Lines.Add('cStat......: ' + IntToStr(ACBrNFe1.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.cStat));
  MemoDados.Lines.Add('xMotivo....: ' + ACBrNFe1.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.xMotivo);
  MemoDados.Lines.Add('chNFe......: ' + ACBrNFe1.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.chNFe);
  MemoDados.Lines.Add('tpEvento...: ' + TpEventoToStr(ACBrNFe1.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.tpEvento));
  MemoDados.Lines.Add('xEvento....: ' + ACBrNFe1.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.xEvento);
  MemoDados.Lines.Add('nSeqEvento.: ' + IntToStr(ACBrNFe1.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.nSeqEvento));
  MemoDados.Lines.Add('CNPJDest...: ' + ACBrNFe1.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.CNPJDest);
  MemoDados.Lines.Add('emailDest..: ' + ACBrNFe1.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.emailDest);
  MemoDados.Lines.Add('dhRegEvento: ' + DateTimeToStr(ACBrNFe1.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.dhRegEvento));
  MemoDados.Lines.Add('Protocolo..: '+ ACBrNFe1.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.nProt);

end;

procedure TFAT_FM_M_CXA_NFE_MDT.btnPesquisaClick(Sender: TObject);
var
  DataInicial,DataFinal:TDateTime;
begin
    Screen.Cursor := crHourGlass;
  try
    inherited;




    if cbbFiltro.ItemIndex = 0 then
      begin
       if trim(txtPesquisa.Text)='' then
         begin
           ShowMessage('Deve ser preenchido o número da nota fiscal.');
           exit;
         end;

       dmGeral.BUS_CD_M_NFE_CXA.Close;
       dmGeral.BUS_CD_M_NFE_CXA.Data :=
       dmGeral.BUS_CD_M_NFE_CXA.DataRequest(
                 VarArrayOf([107,dmGeral.CAD_CD_C_PAR.FieldByName('ID_EMPRESA').AsString,cbbFiltro.ItemIndex,trim(txtPesquisa.Text)]));
      end;

    if cbbFiltro.ItemIndex = 1 then
      begin
        if (txtDtaIni.Text = '  /  /    ') or  (txtDtaFin.Text = '  /  /    ') then
          begin
            ShowMessage('Deve ser preenchido o período');
            exit;
          end;

         DataInicial := StrToDate(txtDtaIni.Text);
         DataFinal   := StrToDate(txtDtaFin.Text);

         if DataInicial > DataFinal then
          begin
            ShowMessage('A data inicial não deve ser maior que a data final.');
            exit;
          end;

         dmGeral.BUS_CD_M_NFE_CXA.Close;
         dmGeral.BUS_CD_M_NFE_CXA.Data :=
         dmGeral.BUS_CD_M_NFE_CXA.DataRequest(
                   VarArrayOf([107,dmGeral.CAD_CD_C_PAR.FieldByName('ID_EMPRESA').AsString,cbbFiltro.ItemIndex,
                                                 txtDtaIni.Text,txtDtaFin.Text]));
      end;
  finally
    Screen.Cursor := crDefault;
  end;
end;

procedure TFAT_FM_M_CXA_NFE_MDT.btnSairClick(Sender: TObject);
begin
  Close;
end;

procedure TFAT_FM_M_CXA_NFE_MDT.cbbFiltroChange(Sender: TObject);
begin
  txtPesquisa.Text := '';
  txtDtaIni.Text := '  /  /    ';
  txtDtaFin.Text := '  /  /    ';
  if cbbFiltro.ItemIndex = 0 then
    begin
      pnlData.Visible := false;
      txtPesquisa.Visible := true;
      btnPesquisa.Left := 311;
    end;

  if cbbFiltro.ItemIndex = 1 then
    begin
      txtPesquisa.Visible := false;
      pnlData.Visible := true;
      pnlData.Top := 55;
      pnlData.Left := 128;
      btnPesquisa.Left := 343;
    end;

end;

procedure TFAT_FM_M_CXA_NFE_MDT.FormKeyPress(Sender: TObject; var Key: Char);
begin
    if Key = chr(27) then
     begin
       Key := #0;
       Close;
     end;
  if (Key = chr(13)) then
     begin
       Perform(wm_NextDlgCtl,0,0);
       Key := #0;
     end;

  if (key= char(9)) then
     key := #0;
end;

procedure TFAT_FM_M_CXA_NFE_MDT.FormShow(Sender: TObject);
begin
   dmGeral.AtualizarGridItens(dgItens,'int_desc_item',10,4);
   pnlData.Visible := false;
   txtPesquisa.Visible := true;
   btnPesquisa.Left := 311;

   dmGeral.BUS_CD_M_NFE_CXA.Close;
   dmGeral.BUS_CD_M_NFE_CXA.Data :=
        dmGeral.BUS_CD_M_NFE_CXA.DataRequest(
                 VarArrayOf([96,0,'','','']));

   txtPesquisa.SetFocus;
   WBResposta.Visible := false;
   WBResposta.Top     := 350;
   MemoResp.Visible   := false;
end;

procedure TFAT_FM_M_CXA_NFE_MDT.LoadXML(RetWS: String; MyWebBrowser: TWebBrowser);
begin
  // v antigo
  //MyMemo.Lines.SaveToFile(PathWithDelim(ExtractFileDir(application.ExeName))+'temp.xml');
  //MyWebBrowser.Navigate(PathWithDelim(ExtractFileDir(application.ExeName))+'temp.xml');


  ACBrUtil.WriteToTXT( PathWithDelim(ExtractFileDir(application.ExeName))+'temp.xml',
                        ACBrUtil.ConverteXMLtoUTF8( RetWS ), False, False);
  MyWebBrowser.Navigate(PathWithDelim(ExtractFileDir(application.ExeName))+'temp.xml');


end;

end.
