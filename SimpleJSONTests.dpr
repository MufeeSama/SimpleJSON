program SimpleJSONTests;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.DateUtils,
  System.IOUtils,
  SimpleJSON;

var
  GPass, GFail: Integer;

procedure Check(const AName: string; ACond: Boolean);
begin
  if ACond then
  begin
    Inc(GPass);
    Writeln('  [通过] ' + AName);
  end
  else
  begin
    Inc(GFail);
    Writeln('  [失败] ' + AName);
  end;
end;

procedure TestArrayWrapperLifecycle;
var
  Json: IJson;
  First, Again: IJson;
  i: Integer;
begin
  Writeln('=== 1. 数组包装生命周期 ===');
  Json := TJson.Parse('{"users":[{"name":"u1","age":20},{"name":"u2","age":25}],"matrix":[[1,2],[3,4]]}');
  Check('解析成功', Assigned(Json));

  for i := 1 to 3 do
    Check(Format('第%d轮 O[0]/O[1] 读取', [i]),
      (Json.A['users'].O[0].S['name'] = 'u1') and
      (Json.A['users'].O[1].I['age'] = 25));

  for i := 1 to 3 do
    Check(Format('第%d轮 嵌套数组读取', [i]),
      (Json.A['matrix'].A[0].I[0] = 1) and (Json.A['matrix'].A[1].I[1] = 4));

  for i := 1 to 1000 do
    Json.A['users'].O[0].S['name'] := 'churn';
  Check('1000 次包装获取/释放无异常', Json.A['users'].O[0].S['name'] = 'churn');

  First := Json.A['users'].O[0];
  First.S['name'] := '改过的名字';
  Check('包装写入同步到底层', Json.A['users'].O[0].S['name'] = '改过的名字');
  Again := Json.A['users'].O[0];
  Check('两次获取读到同一数据', Again.S['name'] = '改过的名字');
  First := nil;
  Again := nil;
  Check('释放包装后父数据仍可读', Json.A['users'].O[0].S['name'] = '改过的名字');

  Json.A['tags'].AddObject.S['t'] := 'x';
  Check('AddObject 返回可用包装', Json.A['tags'].O[0].S['t'] = 'x');
  Json.A['tags'].AddArray.Add('y');
  Check('AddArray 链式可用', Json.A['tags'].A[1].S[0] = 'y');
  Writeln;
end;

procedure TestChildClearNotBreakParent;
var
  Json: IJson;
  Child: IJson;
  Arr: IJsonArray;
begin
  Writeln('=== 2. 子视图 Clear 不破坏父对象 ===');
  Json := TJson.Parse('{"a":{"x":1,"y":2},"list":[1,2,3]}');
  Child := Json.O['a'];
  Child.Clear;
  Check('子对象被清空', Child.Count = 0);
  Check('父对象仍持有该键', Json.Contains('a'));
  Check('父视角子对象为空', Json.O['a'].Count = 0);
  Check('父对象序列化仍有效', Json.ToJSON = '{"a":{},"list":[1,2,3]}');

  Arr := Json.A['list'];
  Arr.Clear;
  Check('共享数组被清空', Arr.Count = 0);
  Check('父视角数组为空', Json.A['list'].Count = 0);
  Check('父对象序列化仍有效(2)', Json.ToJSON = '{"a":{},"list":[]}');

  Child.S['new'] := 'v';
  Check('清空后写入父子同步', Json.O['a'].S['new'] = 'v');

  Child := nil;
  Arr := nil;
  Json.Clear;
  Check('自有根对象 Clear 正常', Json.Count = 0);

  Arr := TJsonArray.Parse('[1,2,3]');
  Arr.Clear;
  Check('自有数组 Clear 正常', Arr.Count = 0);

  Arr := TJsonArray.Parse('[1,2,3]');
  Arr.Delete(0);
  Check('Delete 移除首元素', Arr.ToJSON = '[2,3]');
  Arr := nil;
  Child := nil;
  Json := nil;
  Writeln;
end;

procedure TestDateTimeParsing;
var
  Json: IJson;
  D: TDateTime;

  procedure ExpectOk(const S: string; const Expected: TDateTime);
  var
    V: TDateTime;
  begin
    Check('解析 "' + S + '"', TryParseJSONDateTime(S, V) and (V = Expected));
  end;

  procedure ExpectFail(const S: string);
  var
    V: TDateTime;
  begin
    Check('拒绝非法值 "' + S + '"', not TryParseJSONDateTime(S, V));
  end;

begin
  Writeln('=== 3. 日期时间解析 ===');
  ExpectOk('2024-01-15T09:30:00.123', EncodeDateTime(2024, 1, 15, 9, 30, 0, 123));
  ExpectOk('2024-01-15T09:30:00', EncodeDateTime(2024, 1, 15, 9, 30, 0, 0));
  ExpectOk('2024-01-15T09:30:00+08:00', EncodeDateTime(2024, 1, 15, 9, 30, 0, 0));
  ExpectOk('2024-01-15T09:30:00.123+08:00', EncodeDateTime(2024, 1, 15, 9, 30, 0, 123));
  ExpectOk('2024-01-15T09:30:00-05:00', EncodeDateTime(2024, 1, 15, 9, 30, 0, 0));
  ExpectOk('2024-01-15T09:30:00-0500', EncodeDateTime(2024, 1, 15, 9, 30, 0, 0));
  ExpectOk('2024-01-15T09:30:00Z', EncodeDateTime(2024, 1, 15, 9, 30, 0, 0));
  ExpectOk('2024-01-15T09:30:00.123Z', EncodeDateTime(2024, 1, 15, 9, 30, 0, 123));
  ExpectOk('2024-01-15 09:30:00', EncodeDateTime(2024, 1, 15, 9, 30, 0, 0));
  ExpectOk('2024-01-15 09:30:00.456', EncodeDateTime(2024, 1, 15, 9, 30, 0, 456));
  ExpectOk('2024-01-15t09:30:00', EncodeDateTime(2024, 1, 15, 9, 30, 0, 0));
  ExpectOk('2024-01-15T09:30:00z', EncodeDateTime(2024, 1, 15, 9, 30, 0, 0));
  ExpectOk('2024-01-15T09:30:00,123', EncodeDateTime(2024, 1, 15, 9, 30, 0, 123));
  ExpectOk('2024-01-15T09:30:00.5', EncodeDateTime(2024, 1, 15, 9, 30, 0, 500));
  ExpectOk('2024-01-15T09:30:00.5+08:00', EncodeDateTime(2024, 1, 15, 9, 30, 0, 500));
  ExpectOk('2024-01-15T09:30:00.123456', EncodeDateTime(2024, 1, 15, 9, 30, 0, 123));
  ExpectOk('2024-01-15T09:30', EncodeDateTime(2024, 1, 15, 9, 30, 0, 0));
  ExpectOk('2024-12-31', EncodeDateTime(2024, 12, 31, 0, 0, 0, 0));
  ExpectFail('');
  ExpectFail('garbage');
  ExpectFail('2024-13-01T00:00:00');
  ExpectFail('2024-01-15T25:00:00');
  ExpectFail('2024-01-15T09:30:00abc');

  Json := TJson.Parse('{"t":"2024-01-15T09:30:00.123+08:00"}');
  Check('D 属性读取', Json.D['t'] = EncodeDateTime(2024, 1, 15, 9, 30, 0, 123));
  Check('TryGetD 读取', Json.TryGetD('t', D) and (D = EncodeDateTime(2024, 1, 15, 9, 30, 0, 123)));

  Json := TJson.Create;
  Json.D['now'] := EncodeDateTime(2024, 6, 1, 12, 0, 0, 250);
  Check('D 写入序列化含毫秒', Pos('.250', Json.ToJSON) > 0);
  Check('D 写读往返', Json.D['now'] = EncodeDateTime(2024, 6, 1, 12, 0, 0, 250));

  Json.A['dates'].Add(EncodeDateTime(2024, 3, 1, 8, 0, 0, 0));
  Check('数组 D 元素读取', Json.A['dates'].D[0] = EncodeDateTime(2024, 3, 1, 8, 0, 0, 0));
  Writeln;
end;

procedure TestTryGetBehavior;
var
  Json: IJson;
  S: string;
  I: Integer;
  O: IJson;
begin
  Writeln('=== 4. TryGet 行为守卫 ===');
  Json := TJson.Parse('{"name":"张三","age":"abc","num":42,"flag":null}');

  Check('TryGetS 存在', Json.TryGetS('name', S) and (S = '张三'));
  Check('TryGetI 数字', Json.TryGetI('num', I) and (I = 42));
  Check('TryGetI 非数字串返回 False', not Json.TryGetI('age', I));
  Check('TryGetI 缺键返回 False', not Json.TryGetI('missing', I));
  Check('TryGetS 缺键返回 False 且出参清空', (not Json.TryGetS('missing', S)) and (S = ''));
  Check('TryGetS null 键返回 True 且空串', Json.TryGetS('flag', S) and (S = ''));
  Check('TryGetI null 键返回 True 且为 0', Json.TryGetI('flag', I) and (I = 0));
  Check('TryGetO 类型不符返回 False', not Json.TryGetO('name', O));
  Check('TryGetO 缺键返回 False', not Json.TryGetO('missing', O));
  Writeln;
end;

procedure TestFileRoundtrip;
const
  NoBomFile = 'sj_test_nobom.json';
  BomFile = 'sj_test_bom.json';
var
  Json: IJson;
  Bytes: TBytes;
begin
  Writeln('=== 5. 文件读写 ===');

  // 无 BOM 的 UTF-8 文件（Linux 服务端常见形态）
  Bytes := TEncoding.UTF8.GetBytes('{"名":"值","n":7,"t":"2024-01-01T00:00:00.001"}');
  TFile.WriteAllBytes(NoBomFile, Bytes);
  Json := TJson.ParseFile(NoBomFile);
  Check('ParseFile 无 BOM UTF-8', Assigned(Json) and (Json.S['名'] = '值') and (Json.I['n'] = 7));
  Check('ParseFile 无 BOM 日期', Assigned(Json) and (Json.D['t'] = EncodeDateTime(2024, 1, 1, 0, 0, 0, 1)));

  // 带 BOM（SaveToFile 写出 UTF-8 BOM）
  Json := TJson.Create;
  Json.S['名'] := '值';
  Json.I['n'] := 7;
  Json.D['t'] := EncodeDateTime(2024, 1, 1, 0, 0, 0, 1);
  Json.SaveToFile(BomFile);
  Check('SaveToFile 写出 BOM',
    (Length(TFile.ReadAllBytes(BomFile)) >= 3) and
    (TEncoding.UTF8.GetString(TFile.ReadAllBytes(BomFile), 0, 3) =
     TEncoding.UTF8.GetString(TEncoding.UTF8.GetPreamble)));
  Json := TJson.ParseFile(BomFile);
  Check('ParseFile 带 BOM 往返', Assigned(Json) and (Json.S['名'] = '值') and
    (Json.I['n'] = 7) and (Json.D['t'] = EncodeDateTime(2024, 1, 1, 0, 0, 0, 1)));
  Json := TJson.LoadFromFile(BomFile);
  Check('LoadFromFile 往返', Assigned(Json) and (Json.S['名'] = '值'));

  DeleteFile(NoBomFile);
  DeleteFile(BomFile);
  Writeln;
end;

procedure TestSmoke;
var
  Json, Flat, Src, Cln: IJson;
begin
  Writeln('=== 6. 综合冒烟 ===');
  Json := TJson.Create;
  Json.S['name'] := '测试';
  Json.O['cfg'].S['env'] := 'prod';
  Json.A['items'].Add(1).Add(2).Add(3);
  Check('Path 访问嵌套对象', Json.Path['cfg.env'] = 'prod');
  Check('Path 访问数组元素', Json.Path['items.1'] = '2');
  Check('ToJSON 有效', Pos('"env":"prod"', Json.ToJSON) > 0);

  Flat := Json.Flatten;
  Check('Flatten 展开嵌套', Flat.S['cfg.env'] = 'prod');

  Src := TJson.Parse('{"a":1}');
  Cln := Src.Clone;
  Cln.S['a'] := '改';
  Check('Clone 深拷贝互不影响', (Src.S['a'] = '1') and (Cln.S['a'] = '改'));

  Check('Parse 非对象返回 nil', not Assigned(TJson.Parse('[1,2]')));
  Check('Parse 非法串返回 nil', not Assigned(TJson.Parse('not json')));
  Writeln;
end;

begin
  GPass := 0;
  GFail := 0;
  try
    Writeln('SimpleJSON 回归测试');
    Writeln(StringOfChar('=', 40));
    TestArrayWrapperLifecycle;
    TestChildClearNotBreakParent;
    TestDateTimeParsing;
    TestTryGetBehavior;
    TestFileRoundtrip;
    TestSmoke;
    Writeln(StringOfChar('=', 40));
    Writeln(Format('结果: %d 通过, %d 失败', [GPass, GFail]));
    if GFail > 0 then
      ExitCode := 1;
  except
    on E: Exception do
    begin
      Writeln('未捕获异常: ' + E.ClassName + ' - ' + E.Message);
      ExitCode := 2;
    end;
  end;
  if ParamCount = 0 then
  begin
    Writeln;
    Write('按 Enter 键退出...');
    Readln;
  end;
end.
