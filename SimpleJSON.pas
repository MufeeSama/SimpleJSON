unit SimpleJSON;

interface

uses
  System.SysUtils, System.Classes, System.JSON;

const
  JSON_DATE_FORMAT = 'yyyy-mm-dd"T"hh:nn:ss.zzz';
  MAX_FLATTEN_DEPTH = 128;

type
  TJsonValueType = (jvtNull, jvtString, jvtNumber, jvtBoolean, jvtObject, jvtArray);

  IJson = interface;
  IJsonArray = interface;

  IJsonArray = interface
    ['{FF65B5B8-D083-45B4-82FB-F5972D61569E}']
    function GetCount: Integer;
    function GetS(Index: Integer): string;
    function GetI(Index: Integer): Integer;
    function GetL(Index: Integer): Int64;
    function GetF(Index: Integer): Double;
    function GetB(Index: Integer): Boolean;
    function GetD(Index: Integer): TDateTime;
    function GetO(Index: Integer): IJson;
    function GetA(Index: Integer): IJsonArray;
    function IsNull(Index: Integer): Boolean;
    function GetValueType(Index: Integer): TJsonValueType;

    function Add(const Value: string): IJsonArray; overload;
    function Add(Value: Integer): IJsonArray; overload;
    function Add(Value: Int64): IJsonArray; overload;
    function Add(Value: Double): IJsonArray; overload;
    function Add(Value: Boolean): IJsonArray; overload;
    function Add(Value: TDateTime): IJsonArray; overload;
    function AddNull: IJsonArray;
    function AddObject: IJson;
    function AddArray: IJsonArray;
    procedure Delete(Index: Integer);
    procedure Clear;
    function Clone: IJsonArray;

    function ToJSON: string;
    function Format: string;

    property Count: Integer read GetCount;
    property S[Index: Integer]: string read GetS;
    property I[Index: Integer]: Integer read GetI;
    property L[Index: Integer]: Int64 read GetL;
    property F[Index: Integer]: Double read GetF;
    property B[Index: Integer]: Boolean read GetB;
    property D[Index: Integer]: TDateTime read GetD;
    property O[Index: Integer]: IJson read GetO;
    property A[Index: Integer]: IJsonArray read GetA;
  end;

  IJson = interface
    ['{B4820FE5-BA92-4B9A-8372-1890049ECE26}']
    function GetS(const Key: string): string;
    procedure SetS(const Key, Value: string);
    function GetI(const Key: string): Integer;
    procedure SetI(const Key: string; Value: Integer);
    function GetL(const Key: string): Int64;
    procedure SetL(const Key: string; Value: Int64);
    function GetF(const Key: string): Double;
    procedure SetF(const Key: string; Value: Double);
    function GetB(const Key: string): Boolean;
    procedure SetB(const Key: string; Value: Boolean);
    function GetD(const Key: string): TDateTime;
    procedure SetD(const Key: string; Value: TDateTime);
    function GetO(const Key: string): IJson;
    function GetA(const Key: string): IJsonArray;
    function GetPath(const Path: string): string;

    function IsNull(const Key: string): Boolean;
    procedure SetNull(const Key: string);
    function GetValueType(const Key: string): TJsonValueType;

    function TryGetS(const Key: string; out Value: string): Boolean;
    function TryGetI(const Key: string; out Value: Integer): Boolean;
    function TryGetL(const Key: string; out Value: Int64): Boolean;
    function TryGetF(const Key: string; out Value: Double): Boolean;
    function TryGetB(const Key: string; out Value: Boolean): Boolean;
    function TryGetD(const Key: string; out Value: TDateTime): Boolean;
    function TryGetO(const Key: string; out Value: IJson): Boolean;
    function TryGetA(const Key: string; out Value: IJsonArray): Boolean;

    function Contains(const Key: string): Boolean;
    procedure Remove(const Key: string);
    procedure Clear;
    function GetKeys: TArray<string>;
    function GetCount: Integer;

    function ToJSON: string;
    function Format: string;
    procedure SaveToFile(const FileName: string; WriteBOM: Boolean = False);
    function Clone: IJson;
    function Flatten: IJson; overload;
    function Flatten(const Prefix: string): IJson; overload;

    property S[const Key: string]: string read GetS write SetS;
    property I[const Key: string]: Integer read GetI write SetI;
    property L[const Key: string]: Int64 read GetL write SetL;
    property F[const Key: string]: Double read GetF write SetF;
    property B[const Key: string]: Boolean read GetB write SetB;
    property D[const Key: string]: TDateTime read GetD write SetD;
    property O[const Key: string]: IJson read GetO;
    property A[const Key: string]: IJsonArray read GetA;
    property Path[const Path: string]: string read GetPath;
    property Count: Integer read GetCount;
  end;

  TJsonArray = class;

  TJson = class(TInterfacedObject, IJson)
  private
    FObject: System.JSON.TJSONObject;
    FOwned: Boolean;
    FOwner: IInterface;
    procedure EnsureObject;
    function GetRootOwner: IInterface;
    function GetS(const Key: string): string;
    procedure SetS(const Key, Value: string);
    function GetI(const Key: string): Integer;
    procedure SetI(const Key: string; Value: Integer);
    function GetL(const Key: string): Int64;
    procedure SetL(const Key: string; Value: Int64);
    function GetF(const Key: string): Double;
    procedure SetF(const Key: string; Value: Double);
    function GetB(const Key: string): Boolean;
    procedure SetB(const Key: string; Value: Boolean);
    function GetD(const Key: string): TDateTime;
    procedure SetD(const Key: string; Value: TDateTime);
    function GetO(const Key: string): IJson;
    function GetA(const Key: string): IJsonArray;
    function GetPath(const Path: string): string;
  public
    constructor Create; overload;
    constructor Create(AObject: System.JSON.TJSONObject; AOwned: Boolean = True;
      const AOwner: IInterface = nil); overload;
    destructor Destroy; override;

    class function Parse(const JSONString: string): IJson; static;
    class function ParseFile(const FileName: string): IJson; static;
    class function LoadFromFile(const FileName: string): IJson; static;

    function IsNull(const Key: string): Boolean;
    procedure SetNull(const Key: string);
    function GetValueType(const Key: string): TJsonValueType;

    function TryGetS(const Key: string; out Value: string): Boolean;
    function TryGetI(const Key: string; out Value: Integer): Boolean;
    function TryGetL(const Key: string; out Value: Int64): Boolean;
    function TryGetF(const Key: string; out Value: Double): Boolean;
    function TryGetB(const Key: string; out Value: Boolean): Boolean;
    function TryGetD(const Key: string; out Value: TDateTime): Boolean;
    function TryGetO(const Key: string; out Value: IJson): Boolean;
    function TryGetA(const Key: string; out Value: IJsonArray): Boolean;

    function Contains(const Key: string): Boolean;
    procedure Remove(const Key: string);
    procedure Clear;
    function GetKeys: TArray<string>;
    function GetCount: Integer;

    function ToJSON: string;
    function Format: string;
    procedure SaveToFile(const FileName: string; WriteBOM: Boolean = False);
    function Clone: IJson;
    function Flatten: IJson; overload;
    function Flatten(const Prefix: string): IJson; overload;

    property S[const Key: string]: string read GetS write SetS;
    property I[const Key: string]: Integer read GetI write SetI;
    property L[const Key: string]: Int64 read GetL write SetL;
    property F[const Key: string]: Double read GetF write SetF;
    property B[const Key: string]: Boolean read GetB write SetB;
    property D[const Key: string]: TDateTime read GetD write SetD;
    property O[const Key: string]: IJson read GetO;
    property A[const Key: string]: IJsonArray read GetA;
    property Path[const Path: string]: string read GetPath;
    property Count: Integer read GetCount;
  end;

  TJsonArray = class(TInterfacedObject, IJsonArray)
  private
    FArray: System.JSON.TJSONArray;
    FOwned: Boolean;
    FOwner: IInterface;
    procedure EnsureArray;
    function GetRootOwner: IInterface;
    function GetCount: Integer;
    function GetS(Index: Integer): string;
    function GetI(Index: Integer): Integer;
    function GetL(Index: Integer): Int64;
    function GetF(Index: Integer): Double;
    function GetB(Index: Integer): Boolean;
    function GetD(Index: Integer): TDateTime;
    function GetO(Index: Integer): IJson;
    function GetA(Index: Integer): IJsonArray;
  public
    constructor Create; overload;
    constructor Create(AArray: System.JSON.TJSONArray; AOwned: Boolean = True;
      const AOwner: IInterface = nil); overload;
    destructor Destroy; override;

    class function Parse(const JSONString: string): IJsonArray; static;

    function IsNull(Index: Integer): Boolean;
    function GetValueType(Index: Integer): TJsonValueType;

    function Add(const Value: string): IJsonArray; overload;
    function Add(Value: Integer): IJsonArray; overload;
    function Add(Value: Int64): IJsonArray; overload;
    function Add(Value: Double): IJsonArray; overload;
    function Add(Value: Boolean): IJsonArray; overload;
    function Add(Value: TDateTime): IJsonArray; overload;
    function AddNull: IJsonArray;
    function AddObject: IJson;
    function AddArray: IJsonArray;
    procedure Delete(Index: Integer);
    procedure Clear;
    function Clone: IJsonArray;

    function ToJSON: string;
    function Format: string;

    property Count: Integer read GetCount;
    property S[Index: Integer]: string read GetS;
    property I[Index: Integer]: Integer read GetI;
    property L[Index: Integer]: Int64 read GetL;
    property F[Index: Integer]: Double read GetF;
    property B[Index: Integer]: Boolean read GetB;
    property D[Index: Integer]: TDateTime read GetD;
    property O[Index: Integer]: IJson read GetO;
    property A[Index: Integer]: IJsonArray read GetA;
  end;

function TryParseJSONDateTime(const S: string; out Value: TDateTime): Boolean;

implementation

uses
  System.DateUtils, System.IOUtils;

function IsAllDigits(const S: string): Boolean;
var
  i: Integer;
begin
  Result := S <> '';
  if not Result then
    Exit;
  for i := 1 to Length(S) do
    if (S[i] < '0') or (S[i] > '9') then
      Exit(False);
end;

function TryParseJSONDateTime(const S: string; out Value: TDateTime): Boolean;
var
  Year, Month, Day, Hour, Min, Sec, MSec: Word;
  DateStr, TimeStr, TzStr, MSStr: string;
  P, DotPos, TzHour, TzMin: Integer;
  HasTimeSep: Boolean;
begin
  Result := False;
  Value := 0;
  if S = '' then
    Exit;

  DateStr := S;
  TimeStr := '';
  HasTimeSep := False;

  // 分离日期和时间（'T'/'t' 或空格分隔）
  P := Pos('T', DateStr);
  if P = 0 then
    P := Pos('t', DateStr);
  if P = 0 then
    P := Pos(' ', DateStr);
  if P > 0 then
  begin
    HasTimeSep := True;
    TimeStr := Copy(DateStr, P + 1, MaxInt);
    DateStr := Copy(DateStr, 1, P - 1);
    if TimeStr = '' then
      Exit;
  end;

  // 严格校验日期 yyyy-mm-dd（固定长度 10、'-' 分隔、纯 ASCII 数字）
  if (Length(DateStr) <> 10) or (DateStr[5] <> '-') or (DateStr[8] <> '-') then
    Exit;
  if not (IsAllDigits(Copy(DateStr, 1, 4)) and
          IsAllDigits(Copy(DateStr, 6, 2)) and
          IsAllDigits(Copy(DateStr, 9, 2))) then
    Exit;

  Year := StrToInt(Copy(DateStr, 1, 4));
  Month := StrToInt(Copy(DateStr, 6, 2));
  Day := StrToInt(Copy(DateStr, 9, 2));
  if (Year < 1) or (Year > 9999) or (Month < 1) or (Month > 12) or (Day < 1) or (Day > 31) then
    Exit;

  Hour := 0;
  Min := 0;
  Sec := 0;
  MSec := 0;

  if HasTimeSep then
  begin
    // 校验并剥离时区后缀（Z/z、±hh:mm、±hhmm、±hh）
    if (TimeStr[Length(TimeStr)] = 'Z') or (TimeStr[Length(TimeStr)] = 'z') then
      TimeStr := Copy(TimeStr, 1, Length(TimeStr) - 1)
    else
    begin
      P := Pos('+', TimeStr);
      if P = 0 then
        P := Pos('-', TimeStr);
      if P > 0 then
      begin
        TzStr := Copy(TimeStr, P + 1, MaxInt);
        TimeStr := Copy(TimeStr, 1, P - 1);
        if (Length(TzStr) = 5) and (TzStr[3] = ':') and
           IsAllDigits(Copy(TzStr, 1, 2)) and IsAllDigits(Copy(TzStr, 4, 2)) then
        begin
          TzHour := StrToInt(Copy(TzStr, 1, 2));
          TzMin := StrToInt(Copy(TzStr, 4, 2));
        end
        else if (Length(TzStr) = 4) and IsAllDigits(TzStr) then
        begin
          TzHour := StrToInt(Copy(TzStr, 1, 2));
          TzMin := StrToInt(Copy(TzStr, 3, 2));
        end
        else if (Length(TzStr) = 2) and IsAllDigits(TzStr) then
        begin
          TzHour := StrToInt(TzStr);
          TzMin := 0;
        end
        else
          Exit;

        if (TzHour > 23) or (TzMin > 59) then
          Exit;
      end;
    end;

    if TimeStr = '' then
      Exit;

    // 拆分可选小数秒（ISO 8601 允许 '.' 或 ','）
    DotPos := Pos('.', TimeStr);
    if DotPos = 0 then
      DotPos := Pos(',', TimeStr);
    if DotPos > 0 then
    begin
      MSStr := Copy(TimeStr, DotPos + 1, MaxInt);
      TimeStr := Copy(TimeStr, 1, DotPos - 1);
      if not IsAllDigits(MSStr) then
        Exit;
      if Length(MSStr) > 3 then
        MSStr := Copy(MSStr, 1, 3);
      while Length(MSStr) < 3 do
        MSStr := MSStr + '0';
      MSec := StrToInt(MSStr);
    end;

    // 严格校验时间部分：hh:mm 或 hh:mm:ss（带小数秒时必须为 hh:mm:ss）
    if (Length(TimeStr) = 5) and (DotPos = 0) and (TimeStr[3] = ':') and
       IsAllDigits(Copy(TimeStr, 1, 2)) and IsAllDigits(Copy(TimeStr, 4, 2)) then
    begin
      Hour := StrToInt(Copy(TimeStr, 1, 2));
      Min := StrToInt(Copy(TimeStr, 4, 2));
    end
    else if (Length(TimeStr) = 8) and (TimeStr[3] = ':') and (TimeStr[6] = ':') and
            IsAllDigits(Copy(TimeStr, 1, 2)) and IsAllDigits(Copy(TimeStr, 4, 2)) and
            IsAllDigits(Copy(TimeStr, 7, 2)) then
    begin
      Hour := StrToInt(Copy(TimeStr, 1, 2));
      Min := StrToInt(Copy(TimeStr, 4, 2));
      Sec := StrToInt(Copy(TimeStr, 7, 2));
    end
    else
      Exit;

    if (Hour > 23) or (Min > 59) or (Sec > 59) then
      Exit;
  end;

  Result := TryEncodeDateTime(Year, Month, Day, Hour, Min, Sec, MSec, Value);
  if not Result then
    Value := 0;
end;

{ TJson }

constructor TJson.Create;
begin
  inherited Create;
  FObject := System.JSON.TJSONObject.Create;
  FOwned := True;
  FOwner := nil;
end;

constructor TJson.Create(AObject: System.JSON.TJSONObject; AOwned: Boolean;
  const AOwner: IInterface);
begin
  inherited Create;
  FObject := AObject;
  FOwned := AOwned;
  FOwner := AOwner;
end;

destructor TJson.Destroy;
begin
  if FOwned and Assigned(FObject) then
    FObject.Free;
  FOwner := nil;
  inherited;
end;

procedure TJson.EnsureObject;
begin
  if not Assigned(FObject) then
  begin
    FObject := System.JSON.TJSONObject.Create;
    FOwned := True;
    FOwner := nil;
  end;
end;

function TJson.GetRootOwner: IInterface;
begin
  if Assigned(FOwner) then
    Result := FOwner
  else
    Result := Self;
end;

class function TJson.Parse(const JSONString: string): IJson;
var
  Value: System.JSON.TJSONValue;
begin
  Value := System.JSON.TJSONObject.ParseJSONValue(JSONString);
  if Value is System.JSON.TJSONObject then
    Result := TJson.Create(System.JSON.TJSONObject(Value), True)
  else
  begin
    Value.Free;
    Result := nil;
  end;
end;

class function TJson.ParseFile(const FileName: string): IJson;
var
  Bytes: TBytes;
  Encoding: TEncoding;
  BOMLength: Integer;
begin
  if not TFile.Exists(FileName) then
    Exit(nil);
  // 按字节读取后识别 BOM；无 BOM 时按 UTF-8 解码。
  // 不能用 TFile.ReadAllText(Path, TEncoding.UTF8)：它无条件跳过 3 字节前导码，会破坏无 BOM 文件。
  Bytes := TFile.ReadAllBytes(FileName);
  BOMLength := TEncoding.GetBufferEncoding(Bytes, Encoding);
  if BOMLength = 0 then
    Encoding := TEncoding.UTF8;
  Result := Parse(Encoding.GetString(Bytes, BOMLength, Length(Bytes) - BOMLength));
end;

class function TJson.LoadFromFile(const FileName: string): IJson;
begin
  Result := ParseFile(FileName);
end;

function TJson.GetS(const Key: string): string;
var
  Value: System.JSON.TJSONValue;
begin
  Result := '';
  if Assigned(FObject) and FObject.TryGetValue(Key, Value) then
    Result := Value.Value;
end;

procedure TJson.SetS(const Key, Value: string);
var
  OldPair: System.JSON.TJSONPair;
begin
  EnsureObject;
  OldPair := FObject.RemovePair(Key);
  OldPair.Free;
  FObject.AddPair(Key, Value);
end;

function TJson.GetI(const Key: string): Integer;
var
  Value: System.JSON.TJSONValue;
begin
  Result := 0;
  if Assigned(FObject) and FObject.TryGetValue(Key, Value) and
     not (Value is System.JSON.TJSONNull) then
    TryStrToInt(Value.Value, Result);
end;

procedure TJson.SetI(const Key: string; Value: Integer);
var
  OldPair: System.JSON.TJSONPair;
begin
  EnsureObject;
  OldPair := FObject.RemovePair(Key);
  OldPair.Free;
  FObject.AddPair(Key, Value);
end;

function TJson.GetL(const Key: string): Int64;
var
  Value: System.JSON.TJSONValue;
begin
  Result := 0;
  if Assigned(FObject) and FObject.TryGetValue(Key, Value) and
     not (Value is System.JSON.TJSONNull) then
    TryStrToInt64(Value.Value, Result);
end;

procedure TJson.SetL(const Key: string; Value: Int64);
var
  OldPair: System.JSON.TJSONPair;
begin
  EnsureObject;
  OldPair := FObject.RemovePair(Key);
  OldPair.Free;
  FObject.AddPair(Key, Value);
end;

function TJson.GetF(const Key: string): Double;
var
  Value: System.JSON.TJSONValue;
begin
  Result := 0.0;
  if Assigned(FObject) and FObject.TryGetValue(Key, Value) and
     not (Value is System.JSON.TJSONNull) then
    TryStrToFloat(Value.Value, Result, TFormatSettings.Invariant);
end;

procedure TJson.SetF(const Key: string; Value: Double);
var
  OldPair: System.JSON.TJSONPair;
begin
  EnsureObject;
  OldPair := FObject.RemovePair(Key);
  OldPair.Free;
  FObject.AddPair(Key, Value);
end;

function TJson.GetB(const Key: string): Boolean;
var
  Value: System.JSON.TJSONValue;
begin
  Result := False;
  if Assigned(FObject) and FObject.TryGetValue(Key, Value) and
     not (Value is System.JSON.TJSONNull) then
  begin
    if Value is System.JSON.TJSONBool then
      Result := System.JSON.TJSONBool(Value).AsBoolean
    else
      Result := SameText(Value.Value, 'true');
  end;
end;

procedure TJson.SetB(const Key: string; Value: Boolean);
var
  OldPair: System.JSON.TJSONPair;
begin
  EnsureObject;
  OldPair := FObject.RemovePair(Key);
  OldPair.Free;
  FObject.AddPair(Key, Value);
end;

function TJson.GetD(const Key: string): TDateTime;
var
  Value: System.JSON.TJSONValue;
  StrValue: string;
begin
  Result := 0;
  if Assigned(FObject) and FObject.TryGetValue(Key, Value) and
     not (Value is System.JSON.TJSONNull) then
  begin
    StrValue := Value.Value;
    TryParseJSONDateTime(StrValue, Result);
  end;
end;

procedure TJson.SetD(const Key: string; Value: TDateTime);
var
  OldPair: System.JSON.TJSONPair;
begin
  EnsureObject;
  OldPair := FObject.RemovePair(Key);
  OldPair.Free;
  FObject.AddPair(Key, FormatDateTime(JSON_DATE_FORMAT, Value, TFormatSettings.Invariant));
end;

function TJson.GetO(const Key: string): IJson;
var
  Value: System.JSON.TJSONValue;
  NewObj: System.JSON.TJSONObject;
begin
  Result := nil;
  EnsureObject;
  if FObject.TryGetValue(Key, Value) then
  begin
    if Value is System.JSON.TJSONObject then
      Result := TJson.Create(System.JSON.TJSONObject(Value), False, GetRootOwner);
  end
  else
  begin
    NewObj := System.JSON.TJSONObject.Create;
    FObject.AddPair(Key, NewObj);
    Result := TJson.Create(NewObj, False, GetRootOwner);
  end;
end;

function TJson.GetA(const Key: string): IJsonArray;
var
  Value: System.JSON.TJSONValue;
  NewArr: System.JSON.TJSONArray;
begin
  Result := nil;
  EnsureObject;
  if FObject.TryGetValue(Key, Value) then
  begin
    if Value is System.JSON.TJSONArray then
      Result := TJsonArray.Create(System.JSON.TJSONArray(Value), False, GetRootOwner);
  end
  else
  begin
    NewArr := System.JSON.TJSONArray.Create;
    FObject.AddPair(Key, NewArr);
    Result := TJsonArray.Create(NewArr, False, GetRootOwner);
  end;
end;

function TJson.GetPath(const Path: string): string;
var
  Parts: TArray<string>;
  CurrentValue: System.JSON.TJSONValue;
  CurrentObj: System.JSON.TJSONObject;
  CurrentArr: System.JSON.TJSONArray;
  i, Index: Integer;
  Key: string;
begin
  Result := '';
  if not Assigned(FObject) then
    Exit;
  Parts := Path.Split(['.', '[', ']'], TStringSplitOptions.ExcludeEmpty);
  CurrentValue := FObject;

  for i := 0 to Length(Parts) - 1 do
  begin
    Key := Parts[i];

    if CurrentValue is System.JSON.TJSONObject then
    begin
      CurrentObj := System.JSON.TJSONObject(CurrentValue);
      if not CurrentObj.TryGetValue(Key, CurrentValue) then
        Exit;
    end
    else if CurrentValue is System.JSON.TJSONArray then
    begin
      CurrentArr := System.JSON.TJSONArray(CurrentValue);
      if TryStrToInt(Key, Index) and (Index >= 0) and (Index < CurrentArr.Count) then
        CurrentValue := CurrentArr.Items[Index]
      else
        Exit;
    end
    else
      Exit;
  end;

  if Assigned(CurrentValue) then
    Result := CurrentValue.Value;
end;

function TJson.IsNull(const Key: string): Boolean;
var
  Value: System.JSON.TJSONValue;
begin
  Result := False;
  if Assigned(FObject) and FObject.TryGetValue(Key, Value) then
    Result := Value is System.JSON.TJSONNull;
end;

procedure TJson.SetNull(const Key: string);
var
  OldPair: System.JSON.TJSONPair;
begin
  EnsureObject;
  OldPair := FObject.RemovePair(Key);
  OldPair.Free;
  FObject.AddPair(Key, System.JSON.TJSONNull.Create);
end;

function TJson.GetValueType(const Key: string): TJsonValueType;
var
  Value: System.JSON.TJSONValue;
begin
  Result := jvtNull;
  if not Assigned(FObject) or not FObject.TryGetValue(Key, Value) then
    Exit;
  if Value is System.JSON.TJSONNull then
    Result := jvtNull
  else if Value is System.JSON.TJSONString then
    Result := jvtString
  else if Value is System.JSON.TJSONNumber then
    Result := jvtNumber
  else if Value is System.JSON.TJSONBool then
    Result := jvtBoolean
  else if Value is System.JSON.TJSONObject then
    Result := jvtObject
  else if Value is System.JSON.TJSONArray then
    Result := jvtArray;
end;

function TJson.TryGetS(const Key: string; out Value: string): Boolean;
var
  JSONValue: System.JSON.TJSONValue;
begin
  Value := '';
  Result := Assigned(FObject) and FObject.TryGetValue(Key, JSONValue) and
            not (JSONValue is System.JSON.TJSONNull);
  if Result then
    Value := JSONValue.Value;
end;

function TJson.TryGetI(const Key: string; out Value: Integer): Boolean;
var
  JSONValue: System.JSON.TJSONValue;
begin
  Value := 0;
  Result := Assigned(FObject) and FObject.TryGetValue(Key, JSONValue) and
            not (JSONValue is System.JSON.TJSONNull);
  if Result then
    Result := TryStrToInt(JSONValue.Value, Value);
end;

function TJson.TryGetL(const Key: string; out Value: Int64): Boolean;
var
  JSONValue: System.JSON.TJSONValue;
begin
  Value := 0;
  Result := Assigned(FObject) and FObject.TryGetValue(Key, JSONValue) and
            not (JSONValue is System.JSON.TJSONNull);
  if Result then
    Result := TryStrToInt64(JSONValue.Value, Value);
end;

function TJson.TryGetF(const Key: string; out Value: Double): Boolean;
var
  JSONValue: System.JSON.TJSONValue;
begin
  Value := 0.0;
  Result := Assigned(FObject) and FObject.TryGetValue(Key, JSONValue) and
            not (JSONValue is System.JSON.TJSONNull);
  if Result then
    Result := TryStrToFloat(JSONValue.Value, Value, TFormatSettings.Invariant);
end;

function TJson.TryGetB(const Key: string; out Value: Boolean): Boolean;
var
  JSONValue: System.JSON.TJSONValue;
begin
  Value := False;
  Result := Assigned(FObject) and FObject.TryGetValue(Key, JSONValue) and
            not (JSONValue is System.JSON.TJSONNull);
  if Result then
  begin
    if JSONValue is System.JSON.TJSONBool then
      Value := System.JSON.TJSONBool(JSONValue).AsBoolean
    else if SameText(JSONValue.Value, 'true') then
      Value := True
    else if SameText(JSONValue.Value, 'false') then
      Value := False
    else
      Result := False;
  end;
end;

function TJson.TryGetD(const Key: string; out Value: TDateTime): Boolean;
var
  JSONValue: System.JSON.TJSONValue;
  StrValue: string;
begin
  Value := 0;
  Result := Assigned(FObject) and FObject.TryGetValue(Key, JSONValue) and
            not (JSONValue is System.JSON.TJSONNull);
  if Result then
  begin
    StrValue := JSONValue.Value;
    Result := TryParseJSONDateTime(StrValue, Value);
  end;
end;

function TJson.TryGetO(const Key: string; out Value: IJson): Boolean;
var
  JSONValue: System.JSON.TJSONValue;
begin
  Value := nil;
  Result := Assigned(FObject) and FObject.TryGetValue(Key, JSONValue) and
            (JSONValue is System.JSON.TJSONObject);
  if Result then
    Value := TJson.Create(System.JSON.TJSONObject(JSONValue), False, GetRootOwner);
end;

function TJson.TryGetA(const Key: string; out Value: IJsonArray): Boolean;
var
  JSONValue: System.JSON.TJSONValue;
begin
  Value := nil;
  Result := Assigned(FObject) and FObject.TryGetValue(Key, JSONValue) and
            (JSONValue is System.JSON.TJSONArray);
  if Result then
    Value := TJsonArray.Create(System.JSON.TJSONArray(JSONValue), False, GetRootOwner);
end;

function TJson.Contains(const Key: string): Boolean;
var
  Value: System.JSON.TJSONValue;
begin
  Result := Assigned(FObject) and FObject.TryGetValue(Key, Value);
end;

procedure TJson.Remove(const Key: string);
var
  OldPair: System.JSON.TJSONPair;
begin
  if Assigned(FObject) then
  begin
    OldPair := FObject.RemovePair(Key);
    OldPair.Free;
  end;
end;

procedure TJson.Clear;
var
  i: Integer;
begin
  if not Assigned(FObject) then
    Exit;
  if FOwned then
  begin
    FreeAndNil(FObject);
    FObject := System.JSON.TJSONObject.Create;
  end
  else
    // 非拥有视图：就地清空共享结构，不释放父对象仍持有的容器
    for i := FObject.Count - 1 downto 0 do
      FObject.RemovePair(FObject.Pairs[i].JsonString.Value).Free;
end;

function TJson.GetKeys: TArray<string>;
var
  i: Integer;
begin
  SetLength(Result, 0);
  if not Assigned(FObject) then
    Exit;
  SetLength(Result, FObject.Count);
  for i := 0 to FObject.Count - 1 do
    Result[i] := FObject.Pairs[i].JsonString.Value;
end;

function TJson.GetCount: Integer;
begin
  if Assigned(FObject) then
    Result := FObject.Count
  else
    Result := 0;
end;

function TJson.ToJSON: string;
begin
  if Assigned(FObject) then
    Result := FObject.ToJSON
  else
    Result := '{}';
end;

function TJson.Format: string;
begin
  if Assigned(FObject) then
    Result := FObject.Format
  else
    Result := '{}';
end;

procedure TJson.SaveToFile(const FileName: string; WriteBOM: Boolean);
var
  Bytes, Preamble, Combined: TBytes;
begin
  // 默认按 RFC 8259 写出无 BOM 的 UTF-8；如需兼容旧工具可传 WriteBOM := True
  Bytes := TEncoding.UTF8.GetBytes(Format);
  if WriteBOM then
  begin
    Preamble := TEncoding.UTF8.GetPreamble;
    SetLength(Combined, Length(Preamble) + Length(Bytes));
    if Length(Preamble) > 0 then
      Move(Preamble[0], Combined[0], Length(Preamble));
    if Length(Bytes) > 0 then
      Move(Bytes[0], Combined[Length(Preamble)], Length(Bytes));
    TFile.WriteAllBytes(FileName, Combined);
  end
  else
    TFile.WriteAllBytes(FileName, Bytes);
end;

function TJson.Clone: IJson;
begin
  if Assigned(FObject) then
    Result := TJson.Create(FObject.Clone as System.JSON.TJSONObject, True)
  else
    Result := TJson.Create;
end;

procedure DoFlattenArray(Arr: System.JSON.TJSONArray; const Prefix: string;
  Result: System.JSON.TJSONObject; Depth: Integer); forward;

procedure PutFlatPair(Result: System.JSON.TJSONObject; const Key: string;
  Value: System.JSON.TJSONValue);
var
  OldPair: System.JSON.TJSONPair;
begin
  OldPair := Result.RemovePair(Key);
  OldPair.Free;
  Result.AddPair(Key, Value.Clone as System.JSON.TJSONValue);
end;

procedure DoFlattenObject(Obj: System.JSON.TJSONObject; const Prefix: string;
  Result: System.JSON.TJSONObject; Depth: Integer);
var
  i: Integer;
  Key, NewKey: string;
  Value: System.JSON.TJSONValue;
begin
  if not Assigned(Obj) then
    Exit;
  if Depth > MAX_FLATTEN_DEPTH then
    raise Exception.CreateFmt('JSON nesting depth exceeds maximum limit (%d)', [MAX_FLATTEN_DEPTH]);
  for i := 0 to Obj.Count - 1 do
  begin
    Key := Obj.Pairs[i].JsonString.Value;
    if Prefix <> '' then
      NewKey := Prefix + '.' + Key
    else
      NewKey := Key;
    Value := Obj.Pairs[i].JsonValue;

    if Value is System.JSON.TJSONObject then
      DoFlattenObject(System.JSON.TJSONObject(Value), NewKey, Result, Depth + 1)
    else if Value is System.JSON.TJSONArray then
      DoFlattenArray(System.JSON.TJSONArray(Value), NewKey, Result, Depth + 1)
    else
      PutFlatPair(Result, NewKey, Value);
  end;
end;

procedure DoFlattenArray(Arr: System.JSON.TJSONArray; const Prefix: string;
  Result: System.JSON.TJSONObject; Depth: Integer);
var
  i: Integer;
  NewKey: string;
  Value: System.JSON.TJSONValue;
begin
  if not Assigned(Arr) then
    Exit;
  if Depth > MAX_FLATTEN_DEPTH then
    raise Exception.CreateFmt('JSON nesting depth exceeds maximum limit (%d)', [MAX_FLATTEN_DEPTH]);
  for i := 0 to Arr.Count - 1 do
  begin
    if Prefix <> '' then
      NewKey := Prefix + '.' + IntToStr(i)
    else
      NewKey := IntToStr(i);
    Value := Arr.Items[i];

    if Value is System.JSON.TJSONObject then
      DoFlattenObject(System.JSON.TJSONObject(Value), NewKey, Result, Depth + 1)
    else if Value is System.JSON.TJSONArray then
      DoFlattenArray(System.JSON.TJSONArray(Value), NewKey, Result, Depth + 1)
    else
      PutFlatPair(Result, NewKey, Value);
  end;
end;

function TJson.Flatten: IJson;
var
  ResultObj: System.JSON.TJSONObject;
begin
  ResultObj := System.JSON.TJSONObject.Create;
  try
    if Assigned(FObject) then
      DoFlattenObject(FObject, '', ResultObj, 0);
    Result := TJson.Create(ResultObj, True);
  except
    ResultObj.Free;
    raise;
  end;
end;

function TJson.Flatten(const Prefix: string): IJson;
var
  ResultObj: System.JSON.TJSONObject;
begin
  ResultObj := System.JSON.TJSONObject.Create;
  try
    if Assigned(FObject) then
      DoFlattenObject(FObject, Prefix, ResultObj, 0);
    Result := TJson.Create(ResultObj, True);
  except
    ResultObj.Free;
    raise;
  end;
end;

{ TJsonArray }

constructor TJsonArray.Create;
begin
  inherited Create;
  FArray := System.JSON.TJSONArray.Create;
  FOwned := True;
  FOwner := nil;
end;

constructor TJsonArray.Create(AArray: System.JSON.TJSONArray; AOwned: Boolean;
  const AOwner: IInterface);
begin
  inherited Create;
  FArray := AArray;
  FOwned := AOwned;
  FOwner := AOwner;
end;

destructor TJsonArray.Destroy;
begin
  if FOwned and Assigned(FArray) then
    FArray.Free;
  FOwner := nil;
  inherited;
end;

procedure TJsonArray.EnsureArray;
begin
  if not Assigned(FArray) then
  begin
    FArray := System.JSON.TJSONArray.Create;
    FOwned := True;
    FOwner := nil;
  end;
end;

function TJsonArray.GetRootOwner: IInterface;
begin
  if Assigned(FOwner) then
    Result := FOwner
  else
    Result := Self;
end;

class function TJsonArray.Parse(const JSONString: string): IJsonArray;
var
  Value: System.JSON.TJSONValue;
begin
  Value := System.JSON.TJSONObject.ParseJSONValue(JSONString);
  if Value is System.JSON.TJSONArray then
    Result := TJsonArray.Create(System.JSON.TJSONArray(Value), True)
  else
  begin
    Value.Free;
    Result := nil;
  end;
end;

function TJsonArray.GetCount: Integer;
begin
  if Assigned(FArray) then
    Result := FArray.Count
  else
    Result := 0;
end;

function TJsonArray.GetS(Index: Integer): string;
begin
  Result := '';
  if Assigned(FArray) and (Index >= 0) and (Index < FArray.Count) then
    Result := FArray.Items[Index].Value;
end;

function TJsonArray.GetI(Index: Integer): Integer;
var
  Value: System.JSON.TJSONValue;
begin
  Result := 0;
  if Assigned(FArray) and (Index >= 0) and (Index < FArray.Count) then
  begin
    Value := FArray.Items[Index];
    if not (Value is System.JSON.TJSONNull) then
      TryStrToInt(Value.Value, Result);
  end;
end;

function TJsonArray.GetL(Index: Integer): Int64;
var
  Value: System.JSON.TJSONValue;
begin
  Result := 0;
  if Assigned(FArray) and (Index >= 0) and (Index < FArray.Count) then
  begin
    Value := FArray.Items[Index];
    if not (Value is System.JSON.TJSONNull) then
      TryStrToInt64(Value.Value, Result);
  end;
end;

function TJsonArray.GetF(Index: Integer): Double;
var
  Value: System.JSON.TJSONValue;
begin
  Result := 0.0;
  if Assigned(FArray) and (Index >= 0) and (Index < FArray.Count) then
  begin
    Value := FArray.Items[Index];
    if not (Value is System.JSON.TJSONNull) then
      TryStrToFloat(Value.Value, Result, TFormatSettings.Invariant);
  end;
end;

function TJsonArray.GetB(Index: Integer): Boolean;
var
  Value: System.JSON.TJSONValue;
begin
  Result := False;
  if Assigned(FArray) and (Index >= 0) and (Index < FArray.Count) then
  begin
    Value := FArray.Items[Index];
    if not (Value is System.JSON.TJSONNull) then
    begin
      if Value is System.JSON.TJSONBool then
        Result := System.JSON.TJSONBool(Value).AsBoolean
      else
        Result := SameText(Value.Value, 'true');
    end;
  end;
end;

function TJsonArray.GetD(Index: Integer): TDateTime;
var
  Value: System.JSON.TJSONValue;
  StrValue: string;
begin
  Result := 0;
  if Assigned(FArray) and (Index >= 0) and (Index < FArray.Count) then
  begin
    Value := FArray.Items[Index];
    if not (Value is System.JSON.TJSONNull) then
    begin
      StrValue := Value.Value;
      TryParseJSONDateTime(StrValue, Result);
    end;
  end;
end;

function TJsonArray.GetO(Index: Integer): IJson;
var
  Value: System.JSON.TJSONValue;
begin
  Result := nil;
  if Assigned(FArray) and (Index >= 0) and (Index < FArray.Count) then
  begin
    Value := FArray.Items[Index];
    if Value is System.JSON.TJSONObject then
      Result := TJson.Create(System.JSON.TJSONObject(Value), False, GetRootOwner);
  end;
end;

function TJsonArray.GetA(Index: Integer): IJsonArray;
var
  Value: System.JSON.TJSONValue;
begin
  Result := nil;
  if Assigned(FArray) and (Index >= 0) and (Index < FArray.Count) then
  begin
    Value := FArray.Items[Index];
    if Value is System.JSON.TJSONArray then
      Result := TJsonArray.Create(System.JSON.TJSONArray(Value), False, GetRootOwner);
  end;
end;

function TJsonArray.IsNull(Index: Integer): Boolean;
begin
  Result := False;
  if Assigned(FArray) and (Index >= 0) and (Index < FArray.Count) then
    Result := FArray.Items[Index] is System.JSON.TJSONNull;
end;

function TJsonArray.GetValueType(Index: Integer): TJsonValueType;
var
  Value: System.JSON.TJSONValue;
begin
  Result := jvtNull;
  if not Assigned(FArray) or (Index < 0) or (Index >= FArray.Count) then
    Exit;
  Value := FArray.Items[Index];
  if Value is System.JSON.TJSONNull then
    Result := jvtNull
  else if Value is System.JSON.TJSONString then
    Result := jvtString
  else if Value is System.JSON.TJSONNumber then
    Result := jvtNumber
  else if Value is System.JSON.TJSONBool then
    Result := jvtBoolean
  else if Value is System.JSON.TJSONObject then
    Result := jvtObject
  else if Value is System.JSON.TJSONArray then
    Result := jvtArray;
end;

function TJsonArray.Add(const Value: string): IJsonArray;
begin
  EnsureArray;
  FArray.Add(Value);
  Result := Self;
end;

function TJsonArray.Add(Value: Integer): IJsonArray;
begin
  EnsureArray;
  FArray.Add(Value);
  Result := Self;
end;

function TJsonArray.Add(Value: Int64): IJsonArray;
begin
  EnsureArray;
  FArray.Add(Value);
  Result := Self;
end;

function TJsonArray.Add(Value: Double): IJsonArray;
begin
  EnsureArray;
  FArray.Add(Value);
  Result := Self;
end;

function TJsonArray.Add(Value: Boolean): IJsonArray;
begin
  EnsureArray;
  FArray.Add(Value);
  Result := Self;
end;

function TJsonArray.Add(Value: TDateTime): IJsonArray;
begin
  EnsureArray;
  FArray.Add(FormatDateTime(JSON_DATE_FORMAT, Value, TFormatSettings.Invariant));
  Result := Self;
end;

function TJsonArray.AddNull: IJsonArray;
begin
  EnsureArray;
  FArray.AddElement(System.JSON.TJSONNull.Create);
  Result := Self;
end;

function TJsonArray.AddObject: IJson;
var
  NewObj: System.JSON.TJSONObject;
begin
  EnsureArray;
  NewObj := System.JSON.TJSONObject.Create;
  FArray.Add(NewObj);
  Result := TJson.Create(NewObj, False, GetRootOwner);
end;

function TJsonArray.AddArray: IJsonArray;
var
  NewArr: System.JSON.TJSONArray;
begin
  EnsureArray;
  NewArr := System.JSON.TJSONArray.Create;
  FArray.Add(NewArr);
  Result := TJsonArray.Create(NewArr, False, GetRootOwner);
end;

procedure TJsonArray.Delete(Index: Integer);
begin
  if Assigned(FArray) and (Index >= 0) and (Index < FArray.Count) then
    FArray.Remove(Index).Free;
end;

procedure TJsonArray.Clear;
var
  i: Integer;
begin
  if not Assigned(FArray) then
    Exit;
  if FOwned then
  begin
    FreeAndNil(FArray);
    FArray := System.JSON.TJSONArray.Create;
  end
  else
    // 非拥有视图：就地清空共享结构，逐个移除并释放元素（Remove 只提取不释放）
    for i := FArray.Count - 1 downto 0 do
      FArray.Remove(i).Free;
end;

function TJsonArray.Clone: IJsonArray;
begin
  if Assigned(FArray) then
    Result := TJsonArray.Create(FArray.Clone as System.JSON.TJSONArray, True)
  else
    Result := TJsonArray.Create;
end;

function TJsonArray.ToJSON: string;
begin
  if Assigned(FArray) then
    Result := FArray.ToJSON
  else
    Result := '[]';
end;

function TJsonArray.Format: string;
begin
  if Assigned(FArray) then
    Result := FArray.Format
  else
    Result := '[]';
end;

end.
