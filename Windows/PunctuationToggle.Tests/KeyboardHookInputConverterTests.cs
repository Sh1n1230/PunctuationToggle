namespace PunctuationToggle.Tests;

public class KeyboardHookInputConverterTests
{
    private const int NoFlags = 0;
    private const int F13 = VirtualKeys.F1 + 12;

    // 握りつぶした押し下げでは、GetAsyncKeyState が「離れている」のまま残る（KeyboardHookInputConverter を参照）。
    // その状態を表すため、どのキーも押されていないと答える
    private readonly KeyboardHookInputConverter converter = new(_ => false);

    private KeyboardInput? KeyDown(int virtualKey) =>
        converter.Convert(KeyboardHookInput.KeyDownMessage, virtualKey, NoFlags);

    private KeyboardInput? KeyUp(int virtualKey) =>
        converter.Convert(KeyboardHookInput.KeyUpMessage, virtualKey, NoFlags);

    [Fact]
    public void 握りつぶした押し下げの後の押し下げは_キーの状態が離れたままでもリピートになる()
    {
        converter.RecordSuppressed(KeyDown(F13)!.Value);
        Assert.Equal(KeyboardInput.KeyDown(F13, isRepeat: true), KeyDown(F13));
    }

    [Fact]
    public void 渡した押し下げの後の押し下げは_キーの状態のとおりに決める()
    {
        KeyDown(F13);
        Assert.Equal(KeyboardInput.KeyDown(F13), KeyDown(F13));
    }

    [Fact]
    public void 離した後の押し下げはリピートにならない()
    {
        converter.RecordSuppressed(KeyDown(F13)!.Value);
        KeyUp(F13);
        Assert.Equal(KeyboardInput.KeyDown(F13), KeyDown(F13));
    }

    [Fact]
    public void Resetの後の押し下げはリピートにならない()
    {
        // 離した入力を取りこぼした場合も、Reset で元に戻る
        converter.RecordSuppressed(KeyDown(F13)!.Value);
        converter.Reset();
        Assert.Equal(KeyboardInput.KeyDown(F13), KeyDown(F13));
    }

    [Fact]
    public void 握りつぶしたキーはほかのキーのリピートに影響しない()
    {
        converter.RecordSuppressed(KeyDown(F13)!.Value);
        Assert.Equal(KeyboardInput.KeyDown(VirtualKeys.NonConvert), KeyDown(VirtualKeys.NonConvert));
    }

    [Fact]
    public void 握りつぶした修飾キーは_ほかのキーの押し下げでほかの修飾キーに数える()
    {
        converter.RecordSuppressed(KeyDown(VirtualKeys.RightControl)!.Value);
        Assert.Equal(KeyboardInput.KeyDown(F13, otherModifiersHeld: true), KeyDown(F13));
    }

    [Fact]
    public void キーの状態が押されていれば_握りつぶしていなくてもリピートになる()
    {
        var converterWithKeyHeld = new KeyboardHookInputConverter(virtualKey => virtualKey == F13);
        Assert.Equal(
            KeyboardInput.KeyDown(F13, isRepeat: true),
            converterWithKeyHeld.Convert(KeyboardHookInput.KeyDownMessage, F13, NoFlags));
    }

    [Theory]
    [InlineData(VirtualKeys.NonConvert)]
    [InlineData(F13)]
    public void 修飾キー以外の切り替えキーを押し続けても_キーの状態が離れたままで_1回だけ切り替える(int virtualKey)
    {
        var detector = new TriggerKeyDetector(TriggerKey.FromVirtualKey(virtualKey)!);
        var toggleCount = 0;

        // フックと同じく、判定で渡さないとした押し下げを知らせる。自動リピートの数は任意（2秒ほど押した程度）
        const int keyDownCount = 60;
        for (var index = 0; index < keyDownCount; index++)
        {
            var input = KeyDown(virtualKey)!.Value;
            var decision = detector.Handle(input);
            if (decision.ShouldSuppress)
            {
                converter.RecordSuppressed(input);
            }
            if (decision.ShouldToggle)
            {
                toggleCount++;
            }
        }
        var keyUp = KeyUp(virtualKey)!.Value;
        Assert.True(detector.Handle(keyUp).ShouldSuppress);

        Assert.Equal(1, toggleCount);
    }
}
