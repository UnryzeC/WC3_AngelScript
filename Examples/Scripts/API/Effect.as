namespace EffectAPI
{
    class TimedEffect
    {
        effect m_ef = nil;
        float m_life = 0.f;
        string m_anim = "";

        TimedEffect( effect ef, float life, string anim )
        {
            this.m_ef = ef;
            this.m_life = life;
            this.m_anim = anim;
        }
    }

    timer LifeTimer = nil;
    array<TimedEffect@> TimedEffects;

    effect Create( string model, float x, float y, float facing )
    {
        effect ef = Jass::AddSpecialEffect( model, x, y );
        Jass::SetSpecialEffectFacing( ef, facing );

        return ef;
    }

    effect CreateEx( string model, float x, float y, float height = .0f, float facing = 270.f, float scale = 1.f, float timeScale = 1.f )
    {
        effect ef = Create( model, x, y, facing );
        Jass::SetSpecialEffectHeight( ef, height );
        Jass::SetSpecialEffectScale( ef, scale );
        Jass::SetSpecialEffectTimeScale( ef, timeScale );

        return ef;
    }

    void Remove( effect ef )
    {
        if ( ef == nil ) { return; }

        Jass::SetSpecialEffectVisible( ef, false );
        Jass::DestroyEffect( ef );
    }

    void OnProcessTimedEffects()
    {
        for ( int i = int( TimedEffects.length() ) - 1; i >= 0; i-- )
        {
            TimedEffect@ item = TimedEffects[i];
            item.m_life -= .05f;

            if ( item.m_life <= .0f )
            {
                if ( item.m_anim.isEmpty() )
                {
                    Remove( item.m_ef );
                }
                else
                {
                    Jass::SetSpecialEffectAnimation( item.m_ef, item.m_anim );
                    Jass::DestroyEffect( item.m_ef );
                }

                TimedEffects.removeAt( i );
            }
        }
    }

    void SetTimedLife( effect ef, float time, string anim = "" )
    {
        if ( Jass::IsHandleDestroyed( ef ) ) { return; }

        if ( LifeTimer == nil )
        {
            LifeTimer = Jass::CreateTimer();
            Jass::TimerStart( LifeTimer, .05f, true, function() { OnProcessTimedEffects(); } );
        }

        TimedEffects.insertLast( @TimedEffect( ef, time, anim ) );
    }

    void Dash( unit source, int effCount = 6, float moveStep = 40.f, float initSize = .4f, float sizeStep = .25f, float timeScale = 1.25f, float height = 50.f )
    {
        float angle = Jass::GetUnitFacing( source );
        float x = Jass::MathPointProjectionX( Jass::GetUnitX( source ), angle, 100.f );
        float y = Jass::MathPointProjectionY( Jass::GetUnitY( source ), angle, 100.f );
        effect ef;

        for ( int i = 0; i < effCount; i++ )
        {
            float move = -( moveStep + moveStep * i );

            ef = CreateEx( "GeneralEffects\\ValkDust.mdl", Jass::MathPointProjectionX( x, angle, move ), Jass::MathPointProjectionY( y, angle, move ), height, angle, initSize + sizeStep * i, timeScale );
            Jass::SetSpecialEffectAlpha( ef, 0xA0 );
            Jass::SetSpecialEffectPitch( ef, -90.f );
            SetTimedLife( ef, 4.f );
        }
    }

    void Jump( unit source, int effCount = 6 )
    {
        float x = Jass::GetUnitX( source );
        float y = Jass::GetUnitY( source );
        effect ef;

        Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\NewDirtEx.mdx", x, y ) );

        for ( int i = 0; i < effCount; i++ )
        {
            ef = CreateEx( "GeneralEffects\\ValkDust.mdl", x, y, .0f, Jass::GetRandomReal( .0f, 360.f ), 1.f + .25f * i, Jass::GetRandomReal( .5f, 1.5f ) );
            Jass::SetSpecialEffectAlpha( ef, 0xA0 );
            SetTimedLife( ef, 4.f );
        }
    }

    void InverseDash( unit source, int effCount = 6, float moveStep = 25.f, float initSize = .4f, float sizeStep = .15f, float timeScale = 1.25f, float height = 50.f )
    {
        Dash( source, effCount, -moveStep, initSize, sizeStep, timeScale, height );
    }

    void PushWind( unit source, unit target, float baseHeight = 50.f, float pitch = -90.f )
    {
        float x = Jass::GetUnitX( source );
        float y = Jass::GetUnitY( source );
        float targX = Jass::GetUnitX( target );
        float targY = Jass::GetUnitY( target );
        float angle = Jass::MathAngleBetweenPoints( x, y, targX, targY );
        effect ef;

        for ( int i = 0; i < 3; i++ )
        {
            float move = 25.f + 25.f * i;

            ef = CreateEx( "GeneralEffects\\ValkDust.mdl", Jass::MathPointProjectionX( x, angle, move ), Jass::MathPointProjectionY( y, angle, move ), 50.f, angle, 1.f + .25f * i, 1.f );
            Jass::SetSpecialEffectPitch( ef, pitch );
            SetTimedLife( ef, 4.f );
        }

        ef = CreateEx( "GeneralEffects\\ValkDust.mdl", targX, targY, baseHeight, angle, 1.5f, 2.f );
        Jass::SetSpecialEffectPitch( ef, pitch );
        SetTimedLife( ef, 4.f );

        ef = CreateEx( "GeneralEffects\\SlamEffect.mdl", targX, targY, baseHeight, angle, 1.f, 2.f );
        Jass::SetSpecialEffectPitch( ef, pitch );
        SetTimedLife( ef, 3.f );
    }
}
