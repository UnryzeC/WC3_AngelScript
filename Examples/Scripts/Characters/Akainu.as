#include "Character.as"

namespace Akainu
{
    const uint32 UNIT_TYPE_ID = 'H00I';
    const uint32 ITEM_TYPE_ID = 'I018';
    const uint32 BUFF_TYPE_ID = 'B04H';
    const string MODEL_PATH = "Characters\\Akainu\\Akainu";
    const string ICON_PATH = "Characters\\Akainu\\ReplaceableTextures\\CommandButtons\\BTNAkainuIcon.blp";
    const float SCALE = 1.8f;
    const uint32 D_TYPE_ID = 'A049';
    const uint32 Q_TYPE_ID = 'A04A';
    const uint32 W_TYPE_ID = 'A04C';
    const uint32 E_TYPE_ID = 'A04B';
    const uint32 R_TYPE_ID = 'A04D';
    const uint32 T_TYPE_ID = 'A04E';

    class Hero
    {
        unit m_unit = nil;
        trigger m_spellTrigger = nil;
        trigger m_projectileTrigger = nil;
        group m_enumGroup = nil;

        sound m_sndD1 = nil;
        sound m_sndQ1 = nil;
        sound m_sndW1 = nil;
        sound m_sndE1 = nil;
        sound m_sndR1 = nil;
        sound m_sndR2 = nil;
        sound m_sndT1 = nil;

        Hero( unit u )
        {
            this.m_unit = u;
            this.m_enumGroup = Jass::CreateGroup();

            string path = "Characters\\Akainu\\Sounds\\AkainuSpell";
            this.m_sndD1 = Sound::Create( path + "DSound.mp3" );
            this.m_sndQ1 = Sound::Create( path + "QSound1.mp3" );
            this.m_sndW1 = Sound::Create( path + "WSound1.mp3" );
            this.m_sndE1 = Sound::Create( path + "ESound1.mp3" );
            this.m_sndR1 = Sound::Create( path + "RSound1.mp3" );
            this.m_sndR2 = Sound::Create( path + "RSound2.mp3" );
            this.m_sndT1 = Sound::Create( path + "TSound1.mp3" );

            this.m_spellTrigger = Jass::CreateTrigger();
            TriggerAPI::RegisterUnitEvent
            (
                this.m_spellTrigger,
                Jass::EVENT_UNIT_SPELL_EFFECT,
                u,
                null,
                CallbackFunc( this.OnSpellEffect )
            );

            //this.m_projectileTrigger = Jass::CreateTrigger();
            //TriggerAPI::RegisterUnitEvent
            //(
            //    this.m_projectileTrigger,
            //    Jass::EVENT_UNIT_PROJECTILE_HIT,
            //    u,
            //    null,
            //    CallbackFunc( this.OnProjectileHit )
            //);
        }

        void OnSpellEffect()
        {
            uint aid = Jass::GetAbilityTypeId( Jass::GetSpellAbility() );

            switch ( aid )
            {
                case D_TYPE_ID: SpellD( this ).Start(); break;
                case Q_TYPE_ID: SpellQ( this ).Start(); break;
                case W_TYPE_ID: SpellW( this ).Start(); break;
                case E_TYPE_ID: SpellE( this ).Start(); break;
                case R_TYPE_ID: SpellR( this ).Start(); break;
                case T_TYPE_ID: SpellT( this ).Start(); break;
            }
        }

        //void OnProjectileHit()
        //{
        //    unit source = Jass::GetTriggerProjectileSource( );
        //
        //    if ( source == this.m_unit )
        //    {
        //        projectile proj = Jass::GetTriggerProjectile( );
        //        unit target = Jass::GetTriggerProjectileTargetUnit( );
        //    }
        //}

        void Destroy()
        {
            Jass::RemoveSound( this.m_sndD1 );
            Jass::RemoveSound( this.m_sndQ1 );
            Jass::RemoveSound( this.m_sndW1 );
            Jass::RemoveSound( this.m_sndE1 );
            Jass::RemoveSound( this.m_sndR1 );
            Jass::RemoveSound( this.m_sndR2 );
            Jass::RemoveSound( this.m_sndT1 );

            Jass::DestroyGroup( this.m_enumGroup );
            Jass::DestroyTrigger( this.m_spellTrigger );
            this.m_unit = nil;
        }
    }

    class Spell : SpellInstance
    {
        Hero@ m_hero;

        Spell( Hero@ h )
        {
            super();
            @this.m_hero = @h;
            this.m_enumGroup = h.m_enumGroup;
        }
    }

    class SpellD : Spell
    {
        effect m_headEffect = nil;

        SpellD( Hero@ h )
        {
            super( h );
        }

        void OnTick() override
        {
            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndD1, 100.f, 0.f );
                this.m_headEffect = Jass::AddSpecialEffectTarget( "GeneralEffects\\lavaspray.mdx", this.m_source, "head" );
                this.m_effects.insertLast( this.m_headEffect );
            }

            if ( this.Counter( 0, 50 ) )
            {
                if ( Jass::GetUnitAbilityLevel( this.m_source, BUFF_TYPE_ID ) <= 0 )
                {
                    this.Release();
                    return;
                }

                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                float dmg = 12.5f * Jass::GetHeroLevel( this.m_source ) + .1f * Jass::GetHeroInt( this.m_source, true );

                Jass::GroupEnumUnitsInRange( this.m_enumGroup, x, y, 300.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        if ( DamageTarget( this.m_source, u, dmg ) )
                        {
                            Jass::DestroyEffect( Jass::AddSpecialEffectTarget( "Abilities\\Weapons\\FireBallMissile\\FireBallMissile.mdl", u, "chest" ) );
                        }
                    }
                }
            }
        }
    }

    class SpellQ : Spell
    {
        SpellQ( Hero@ h )
        {
            super( h );
        }

        void OnTick() override
        {
            if ( this.Stop( 1 ) )
            {
                Jass::StopSound( this.m_hero.m_sndR1, false, false );
                Jass::StopSound( this.m_hero.m_sndR2, false, false );
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndR2, 90.f, 0.f );
                StunUnit( this.m_source, .25f );
                Jass::SetUnitPathing( this.m_source, false );
                Jass::SetUnitAnimation( this.m_source, "spell three" );
            }

            if ( this.Counter( 0, 10 ) )
            {
                StunUnit( this.m_source, .10f );
                //DisableTeleport( this.m_target, .10f ); // this adds up
            }

            float x = Jass::GetUnitX( this.m_source );
            float y = Jass::GetUnitY( this.m_source );
            float targX = Jass::GetUnitX( this.m_target );
            float targY = Jass::GetUnitY( this.m_target );
            float dist = Jass::MathDistanceBetweenPoints( x, y, targX, targY );
            float angle = Jass::MathAngleBetweenPoints( x, y, targX, targY );
            float moveX = Jass::MathPointProjectionX( x, angle, 20.f );
            float moveY = Jass::MathPointProjectionY( y, angle, 20.f );

            if ( dist > 150.f )
            {
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\NewDirtEx.mdx", x, y ) );
                SetUnitXY( this.m_source, moveX, moveY );
                Jass::SetUnitFacingInstant( this.m_source, angle );
            }
            else
            {
                Sound::PlayWithVolume( this.m_hero.m_sndR1, 90.f, 0.f );
                Jass::SetUnitAnimation( this.m_source, "spell two" );

                effect ef;
                // "Units\\Creeps\\LavaSpawn\\LavaSpawn.mdl"

                ef = EffectAPI::CreateEx( "Abilities\\Weapons\\DemolisherFireMissile\\DemolisherFireMissile.mdl", moveX, moveY, 50.f, angle, 1.f, 1.f );
                Jass::SetSpecialEffectPitch( ef, -90.f );
                Jass::DestroyEffect( ef );

                ef = EffectAPI::CreateEx( "GeneralEffects\\t_huobao.mdl", moveX, moveY, 100.f, angle, 1.f, 1.f );
                Jass::SetSpecialEffectPitch( ef, -90.f );
                EffectAPI::SetTimedLife( ef, 2.f );

                for ( int i = 0; i < 3; i++ )
                {
                    float face = 120.f * i;
                    moveX = Jass::MathPointProjectionX( targX, face, 150.f );
                    moveY = Jass::MathPointProjectionY( targY, face, 150.f );

                    Jass::DestroyEffect( EffectAPI::CreateEx( "Units\\Creeps\\LavaSpawn\\LavaSpawn.mdl", moveX, moveY, .0f, .0f, 1.5f, 1.f ) );
                    Jass::DestroyEffect( EffectAPI::CreateEx( "Characters\\Akainu\\magmablast2.mdl", moveX, moveY, 120.f, face, .5f, 1.5f ) );
                }

                float dmg = 200.f + 25.f * Jass::GetHeroLevel( this.m_source ) + .5f * Jass::GetHeroInt( this.m_source, true );
                Jass::GroupEnumUnitsInRange( this.m_enumGroup, Jass::GetUnitX( this.m_target ), Jass::GetUnitY( this.m_target ), 300.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        DamageTarget( this.m_source, u, dmg );
                        if ( u == this.m_target )
                        {
                            StunUnit( u, 2.f );
                            War3Image::DisplaceLinear( this.m_target, angle, -300.f, .4f, .01f, false, false );
                        }
                    }
                }

                this.Release();
            }
        }
    }

    class SpellW : Spell
    {
        SpellW( Hero@ h )
        {
            super( h );
        }

        void OnTick() override
        {
            if ( this.Stop( 0 ) )
            {
                Jass::StopSound( this.m_hero.m_sndE1, false, false );
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );

                Sound::PlayWithVolume( this.m_hero.m_sndE1, 90.f, 0.f );
                StunUnit( this.m_source, .5f );
                Jass::SetUnitAnimation( this.m_source, "spell one" );

                effect ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", x, y, .0f, .0f, 1.5f, 1.f );
                EffectAPI::SetTimedLife( ef, 4.f );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\NewDirtEx.mdx", x, y ) );
                Displacer::Unit::Move( this.m_source, this.m_angle, this.m_distance, .5f, .01f, 600.f );
            }
            else if ( ticks == 50 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                effect ef;

                ef = EffectAPI::CreateEx( "GeneralEffects\\FuzzyStomp.mdl", x, y, .0f, .0f, 1.5f, 1.f );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\LightningStrike1.mdx", x, y ) );

                for ( int i = 0; i < 4; i++ )
                {
                    ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", x, y, .0f, Jass::GetRandomReal( 0.f, 360.f ), 1.5f, 1.25f );
                    EffectAPI::SetTimedLife( ef, 4.f );

                    ef = EffectAPI::CreateEx( "Characters\\Akainu\\magmablast2.mdl", x, y, .0f, 90.f * i, .5f, 1.5f );
                    EffectAPI::SetTimedLife( ef, 2.f );
                }

                float dmg = 250.f + 50.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );
                Jass::GroupEnumUnitsInRange( this.m_enumGroup, x, y, 350.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        DamageTarget( this.m_source, u, dmg );
                        StunUnit( u, 1.f );
                    }
                }

                this.Release();
            }
        }
    }

    class SpellE : Spell
    {
        SpellE( Hero@ h )
        {
            super( h );
        }

        void OnTick() override
        {
            if ( this.Stop( 1 ) )
            {
                Jass::StopSound( this.m_hero.m_sndR1, false, false );
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                StunUnit( this.m_source, .25f );
                Jass::SetUnitTimeScale( this.m_source, 2.f );
                Jass::SetUnitAnimation( this.m_source, "attack" );
            }
            else if ( ticks == 20 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );

                Jass::SetUnitTimeScale( this.m_source, 1.f );

                projectile proj = Jass::CreateProjectile( 'B-Mi', Jass::MathPointProjectionX( x, this.m_angle, 40.f ), Jass::MathPointProjectionY( y, this.m_angle, 40.f ), Jass::GetUnitZ( this.m_source ) + 100.f, this.m_angle );

                Jass::SetProjectileUnitData( proj, this.m_source, 0 );
                Jass::SetProjectileModel( proj, "Characters\\Akainu\\magmablast2.mdl" ); // Characters\\Akainu\\moon_shin_mg1.mdl
                Jass::SetProjectileScale( proj, 1.5f );
                Jass::SetProjectileDamage( proj, 0, 250.f + 50.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true ) );
                Jass::SetProjectileAttackType( proj, Jass::ATTACK_TYPE_NORMAL );
                Jass::SetProjectileDamageType( proj, 0, Jass::DAMAGE_TYPE_MAGIC );
                Jass::SetProjectileWeaponType( proj, Jass::WEAPON_TYPE_WHOKNOWS );
                Jass::SetProjectileArc( proj, .0f );
                Jass::SetProjectileSpeed( proj, 1500.f );
                Jass::LaunchProjectileTarget( proj, this.m_target );

                this.Release();
            }
        }
    }

    class SpellR : Spell
    {
        group m_hitGroup = nil;
        float m_effectDist = 0.f;

        SpellR( Hero@ h )
        {
            super( h );
            this.m_hitGroup = Jass::CreateGroup();
        }

        void CleanupGroup()
        {
            if ( this.m_hitGroup != nil )
            {
                Jass::GroupClear( this.m_hitGroup );
                Jass::DestroyGroup( this.m_hitGroup );
                this.m_hitGroup = nil;
            }
        }

        void OnTick() override
        {
            if ( this.Stop( 0 ) )
            {
                Jass::StopSound( this.m_hero.m_sndQ1, false, false );
                Jass::StopSound( this.m_hero.m_sndR2, false, false );
                this.CleanupGroup();
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndQ1, 90.f, 0.f );
                Jass::SetUnitTimeScale( this.m_source, 2.f );
                StunUnit( this.m_source, .2f );
                Jass::SetUnitAnimation( this.m_source, "attack" );
            }
            else if ( ticks == 20 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );

                effect ef = EffectAPI::CreateEx( "Characters\\Akainu\\moon_shin_dph23.mdl", Jass::MathPointProjectionX( x, this.m_angle, 300.f ), Jass::MathPointProjectionY( y, this.m_angle, 300.f ), 100.f, this.m_angle, 2.f, 1.f );
                EffectAPI::SetTimedLife( ef, 1.f );

                Jass::SetUnitTimeScale( this.m_source, 1.f );
                Sound::PlayWithVolume( this.m_hero.m_sndR2, 60.f, 0.f );
            }
            else if ( ticks > 20 )
            {
                this.m_effectDist += 100.f;
                float x = Jass::MathPointProjectionX( this.m_sourceX, this.m_angle, this.m_effectDist );
                float y = Jass::MathPointProjectionY( this.m_sourceY, this.m_angle, this.m_effectDist );

                for ( int i = 0; i < 2; i++ )
                {
                    float efAngle = Jass::GetRandomReal( 0.f, 360.f );
                    float efDist = Jass::GetRandomReal( 0.f, 500.f );
                    float efX = Jass::MathPointProjectionX( x, efAngle, efDist );
                    float efY = Jass::MathPointProjectionY( y, efAngle, efDist );

                    Jass::DestroyEffect( EffectAPI::CreateEx( "Characters\\Akainu\\magmablast2.mdl", efX, efY, 120.f, Jass::GetRandomReal( 0.f, 360.f ), .5f, 1.f ) );
                    Jass::DestroyEffect( Jass::AddSpecialEffect( "abilities\\weapons\\catapult\\catapultmissile.mdl", efX, efY ) );
                }

                float dmg = 100.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );
                Jass::GroupEnumUnitsInRange( this.m_enumGroup, x, y, 500.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) && !Jass::IsUnitInGroup( u, this.m_hitGroup ) )
                    {
                        DamageTarget( this.m_source, u, dmg );
                        StunUnit( u, 1.f );
                        Jass::GroupAddUnit( this.m_hitGroup, u );
                    }
                }

                if ( this.m_effectDist >= 1500.f )
                {
                    this.CleanupGroup();
                    this.Release();
                }
            }
        }
    }

    class SpellT : Spell
    {
        int m_spawnedCount = 0;

        SpellT( Hero@ h )
        {
            super( h );
        }

        void OnTick() override
        {
            if ( this.Stop( 0 ) )
            {
                Jass::StopSound( this.m_hero.m_sndT1, false, false );
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                StunUnit( this.m_source, 50 * .025f );
                Sound::PlayWithVolume( this.m_hero.m_sndT1, 100.f, 0.f );
                Jass::SetUnitAnimation( this.m_source, "Spell" );
            }
            else if ( ticks >= 10 )
            {
                if ( this.Counter( 0, 5 ) )
                {
                    if ( this.m_spawnedCount < 50 )
                    {
                        float dist = Jass::GetRandomReal( 0.f, 550.f );
                        float face = Jass::GetRandomReal( 0.f, 360.f );

                        effect ef = EffectAPI::CreateEx
                        (
                            "Characters\\Akainu\\moon_shin_dph12.mdl",
                            Jass::MathPointProjectionX( this.m_targetX, face, dist ),
                            Jass::MathPointProjectionY( this.m_targetY, face, dist ),
                            1000.f,
                            Jass::GetRandomReal( 0.f, 360.f ),
                            .4f,
                            .0f
                        );
                        Jass::SetSpecialEffectAnimationOffsetPercent( ef, .75f );
                        this.m_effects.insertLast( ef );
                        this.m_spawnedCount++;
                    }
                }

                float dmg = 25.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true ) * .05f;

                for ( int i = 0; i < int( this.m_effects.length() ); i++ )
                {
                    effect ef = this.m_effects[i];
                    float x = Jass::GetSpecialEffectX( ef );
                    float y = Jass::GetSpecialEffectY( ef );
                    float angle = Jass::MathAngleBetweenPoints( x, y, this.m_targetX, this.m_targetY );
                    float dist = Jass::MathDistanceBetweenPoints( x, y, this.m_targetX, this.m_targetY );
                    float newHeight = Jass::GetSpecialEffectHeight( ef ) - Jass::GetRandomReal( 15.f, 25.f );

                    if ( dist >= 20.f )
                    {
                        Jass::SetSpecialEffectX( ef, Jass::MathPointProjectionX( x, angle, 20.f ) );
                        Jass::SetSpecialEffectY( ef, Jass::MathPointProjectionY( y, angle, 20.f ) );
                    }
                    Jass::SetSpecialEffectHeight( ef, newHeight );

                    if ( newHeight <= .0f )
                    {
                        Jass::GroupEnumUnitsInRange( this.m_enumGroup, Jass::GetSpecialEffectX( ef ), Jass::GetSpecialEffectY( ef ), 500.f, nil );

                        for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                        {
                            if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                            {
                                DamageTarget( this.m_source, u, dmg );
                            }
                        }

                        Jass::SetSpecialEffectTimeScale( ef, 1.f );
                        Jass::DestroyEffect( ef );
                        this.m_effects.removeAt( i );
                        i--;
                    }
                }

                if ( this.m_effects.length() == 0 && this.m_spawnedCount > 0 )
                {
                    this.Release();
                }
            }
        }
    }

    void Init( unit u )
    {
        if ( u == nil )
        {
            return;
        }

        uint64 hid = Jass::GetHandleId( u );

        if ( !Character::ActiveHeroes.exists( hid ) )
        {
            Character::ActiveHeroes.set( hid, @Hero( u ) );
        }
    }

    void Release( unit u )
    {
        if ( u == nil )
        {
            return;
        }

        uint64 hid = Jass::GetHandleId( u );
        Hero@ heroObj = null;

        if ( Character::ActiveHeroes.get( hid, @heroObj ) && !( heroObj is null ) )
        {
            heroObj.Destroy();
            Character::ActiveHeroes.delete( hid );
        }
    }

    Character::Info GetInfo()
    {
        return Character::Info( UNIT_TYPE_ID, ITEM_TYPE_ID, BUFF_TYPE_ID, ICON_PATH, MODEL_PATH, SCALE );
    }

    void AddData( hashtable ht )
    {
        GetInfo().AddData( ht );
    }
}
