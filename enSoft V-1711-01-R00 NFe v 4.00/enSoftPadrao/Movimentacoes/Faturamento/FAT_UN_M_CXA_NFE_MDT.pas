unit FAT_UN_M_CXA_NFE_MDT;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, ACBrNFe,pcnConversao,ACBrUtil,  ACBrUtil.FilesIO,
  Vcl.OleCtrls, SHDocVw,
  cxGraphics, cxLookAndFeels, cxLookAndFeelPainters, Vcl.Menus, cxButtons,
  Vcl.StdCtrls, Vcl.ImgList, System.Actions, Vcl.ActnList, Vcl.Grids,
  vcl.wwdbigrd, vcl.wwdbgrid, Vcl.ExtCtrls, Data.DB, vcl.wwdatsrc, Vcl.Mask,
  JvExMask, JvToolEdit,pcnAuxiliar;

type
  TFAT_FM_M_CXA_NFE_MDT = class(TForm)
    pnlTop: TPanel;
    pnlPrincipal: TPanel;
    pnlDados: TPanel;
    lbTitulo: TLabel;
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
    MemoResp: TMemo;
    memoRespWS: TMemo;
    txtNroChave: TEdit;
    txtNroDoLote: TEdit;
    txtCNPJautor: TEdit;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    WBResposta: TWebBrowser;
    procedure btnCorrecaoClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnSairClick(Sender: TObject);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    procedure txtNroChaveExit(Sender: TObject);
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

uses uDmGeral, enFunc;

procedure TFAT_FM_M_CXA_NFE_MDT.btnCorrecaoClick(Sender: TObject);
var
  Chave, idLote, CNPJ, Titulo, Justificativa: string;
  AtpEvento: TpcnTpEvento;
  PathArq, NomeArquivo: string;
begin

  AtpEvento := teManifDestDesconhecimento;

  Titulo := 'Manifestação Destinatario - ' + StringReplace(TpEventoToDescStr(AtpEvento),'ManifDest','',[rfReplaceAll]);

  Chave:='';

  if trim(txtNroChave.text) = '' then
     begin
       Showmessage('O nro da chave da NF-e deve ser informada.');
       exit;
     end;

  if Trim(txtNroChave.Text) = '' then
     begin
       ShowMessage('O nro da chave da NF-e deve ser informado.');
       txtNroChave.SetFocus;
       Exit;
     end;

  if Length(Trim(txtNroChave.Text)) <> 44 then
     begin
       ShowMessage('A chave da NF-e deve conter 44 dígitos.');
       txtNroChave.SetFocus;
       Exit;
     end;

  if not ValidarChave('NFe' + Trim(txtNroChave.Text)) then
     begin
       ShowMessage('Chave de acesso da NF-e inválida.');
       txtNroChave.SetFocus;
       Exit;
     end;

  if Copy(Trim(txtNroChave.Text), 21, 2) <> '55' then
     begin
       ShowMessage('A chave informada não pertence a uma NF-e modelo 55.');
       txtNroChave.SetFocus;
       Exit;
     end;

  Chave := txtNroChave.Text;

  idLote := '1';


  if not(InputQuery(Titulo, 'Numero do Lote de envio do Evento', idLote)) then
     exit;

  if trim(txtCNPJautor.text) = '' then
     begin
       Showmessage('O CNPJ deve ser preenchido.');
       exit;
     end;

  if not VerCNPJ(txtCNPJautor.text)  then
     begin
       Showmessage('O CNPJ é inválido.');
       exit;
     end;

  CNPJ := txtCNPJautor.text;


 { if trim(txtJustificativa.text) = '' then
     begin
       Showmessage('A justificativa deve ser preenchida.');
       exit;
     end;}

 // if length(trim(txtJustificativa.text)) < 14 then
 //    begin
 //      Showmessage('O campo justificativa deve ter no mínimo 15 caracteres.');
 //      exit;
  //   end;

  MemoDados.Lines.Clear;
  MemoResp.Lines.Clear;
  memoRespWS.Lines.Clear;

//  Justificativa := txtJustificativa.text;


  PathArq := ExtractFilePath(Application.ExeName) +
             'emp' +
             dmGeral.CAD_CD_C_PAR.FieldByName('ID_EMPRESA').Text +
             '\ManifestoNfeDesconhecido\';

  // Cria o diretório caso não exista
  if not DirectoryExists(PathArq) then
    if not ForceDirectories(PathArq) then
      raise Exception.Create('Não foi possível criar o diretório: ' + PathArq);

  // Monta o nome do arquivo
  // Utiliza HH-NN-SS porque ":" não é permitido em nomes de arquivos Windows
  NomeArquivo := PathArq +
                 'ManifNFeDesconhecido_' +
                 FormatDateTime('dd-mm-yyyy_hh-nn-ss', Now) +
                 '.txt';



  NFE.EventoNFe.Evento.Clear;

  with NFE.EventoNFe.Evento.New do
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
        //InfEvento.detEvento.xJust := Justificativa;
      end;

  NFE.EnviarEvento(StrToInt(idLote));

  MemoResp.Lines.Text := NFE.WebServices.EnvEvento.RetWS;
  memoRespWS.Lines.Text := NFE.WebServices.EnvEvento.RetornoWS;

  LoadXML(NFE.WebServices.EnvEvento.RetornoWS, WBResposta);

  MemoDados.Lines.Add('');
  MemoDados.Lines.Add('Retorno do Evento');
  MemoDados.Lines.Add('');
  MemoDados.Lines.Add('Id.........: ' + NFE.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.Id);
  MemoDados.Lines.Add('tpAmb......: ' + TpAmbToStr(NFE.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.TpAmb));
  MemoDados.Lines.Add('verAplic...: ' + NFE.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.verAplic);
  MemoDados.Lines.Add('cOrgao.....: ' + IntToStr(NFE.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.cOrgao));
  MemoDados.Lines.Add('cStat......: ' + IntToStr(NFE.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.cStat));
  MemoDados.Lines.Add('xMotivo....: ' + NFE.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.xMotivo);
  MemoDados.Lines.Add('chNFe......: ' + NFE.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.chNFe);
  MemoDados.Lines.Add('tpEvento...: ' + TpEventoToStr(NFE.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.tpEvento));
  MemoDados.Lines.Add('xEvento....: ' + NFE.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.xEvento);
  MemoDados.Lines.Add('nSeqEvento.: ' + IntToStr(NFE.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.nSeqEvento));
  MemoDados.Lines.Add('CNPJDest...: ' + NFE.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.CNPJDest);
  MemoDados.Lines.Add('emailDest..: ' + NFE.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.emailDest);
  MemoDados.Lines.Add('dhRegEvento: ' + DateTimeToStr(NFE.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.dhRegEvento));
  MemoDados.Lines.Add('Protocolo..: '+ NFE.WebServices.EnvEvento.EventoRetorno.retEvento[0].RetInfEvento.nProt);


  // Salva o TXT
  MemoDados.Lines.SaveToFile(NomeArquivo, TEncoding.UTF8);

  ShowMessage('Arquivo TXT gerado com sucesso!' + sLineBreak +
              NomeArquivo);

end;

procedure TFAT_FM_M_CXA_NFE_MDT.btnSairClick(Sender: TObject);
begin
  Close;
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
   WBResposta.Visible := false;
   WBResposta.Top     := 350;
   MemoResp.Visible   := false;
end;

procedure TFAT_FM_M_CXA_NFE_MDT.LoadXML(RetWS: String; MyWebBrowser: TWebBrowser);
begin
  // v antigo
  //MyMemo.Lines.SaveToFile(PathWithDelim(ExtractFileDir(application.ExeName))+'temp.xml');
  //MyWebBrowser.Navigate(PathWithDelim(ExtractFileDir(application.ExeName))+'temp.xml');

  //
  //ACBrUtil.WriteToTXT( PathWithDelim(ExtractFileDir(application.ExeName))+'temp.xml',
  //                      ACBrUtil.ConverteXMLtoUTF8( RetWS ), False, False);
  //MyWebBrowser.Navigate(PathWithDelim(ExtractFileDir(application.ExeName))+'temp.xml');




  ACBrUtil.FilesIO.WriteToTXT(PathWithDelim(ExtractFileDir(application.ExeName)) + 'temp.xml',
                      RetWS, False, False);

  MyWebBrowser.Navigate(PathWithDelim(ExtractFileDir(application.ExeName)) + 'temp.xml');

  if NFE.NotasFiscais.Count > 0then
    MemoResp.Lines.Add('Empresa: ' + NFE.NotasFiscais.Items[0].NFe.Emit.xNome);


end;

procedure TFAT_FM_M_CXA_NFE_MDT.txtNroChaveExit(Sender: TObject);
var
  Chave, NroNFe: string;
begin

  Chave := Trim(txtNroChave.Text);

  if Trim(Chave) <> '' then
     begin
       if Length(Chave) = 44 then
         begin
           // Extrai o número da NF-e (posições 26 a 34)
           NroNFe := Copy(Chave, 26, 9);

           // Número da NF-e + numeral 1
           txtNroDoLote.Text := IntToStr(StrToInt64(NroNFe)) + '1';
        end;
     end;
end;

end.
