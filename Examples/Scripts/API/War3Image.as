namespace War3Image
{
    string LINEAR_MODEL = "Abilities\\Weapons\\AncientProtectorMissile\\AncientProtectorMissile.mdl";
    table ActiveArcDisplacements;

    bool DisplaceToTarget( war3image source, war3image target, float speed, float minDist )
    {
        float x = Jass::GetWar3ImageX( source );
        float y = Jass::GetWar3ImageY( source );
        float targX = Jass::GetWar3ImageX( target );
        float targY = Jass::GetWar3ImageY( target );
        float angle = Jass::MathAngleBetweenPoints( x, y, targX, targY );
        float dist = Jass::MathDistanceBetweenPoints( x, y, targX, targY );

        Jass::SetWar3ImageFacing( source, angle, true );

        if ( dist > minDist )
        {
            x = Jass::MathPointProjectionX( x, angle, speed );
            y = Jass::MathPointProjectionY( y, angle, speed );
            dist = Jass::MathDistanceBetweenPoints( x, y, targX, targY );
            Jass::SetWar3ImagePosition( source, x, y );
        }

        return dist <= minDist;
    }

    class ArcTask
    {
        timer m_timer = nil;
        war3image m_source = nil;
        uint64 m_sourceHid = 0;
        float m_heightOrig = 0.f;
        float m_angle = 0.f;
        float m_step = 0.f;
        float m_heightMax = 0.f;
        float m_heightStep = 0.f;
        float m_srcX = 0.f;
        float m_srcY = 0.f;
        int m_magnitude = 0;
        int m_magnitudeMax = 0;

        ArcTask( war3image source, uint64 shid, float angle, float dist, float time, float rate, float heightMax )
        {
            this.m_source = source;
            this.m_sourceHid = shid;
            this.m_srcX = Jass::GetWar3ImageX( source );
            this.m_srcY = Jass::GetWar3ImageY( source );
            this.m_magnitudeMax = Jass::R2I( time / rate );
            this.m_magnitude = 0;
            this.m_step = dist / this.m_magnitudeMax;
            this.m_heightStep = 1.f / this.m_magnitudeMax;
            this.m_heightOrig = Jass::GetWar3ImageHeight( source );
            this.m_angle = angle;
            this.m_heightMax = heightMax;

            ActiveArcDisplacements.set( shid, @this );

            this.m_timer = Jass::CreateTimer();
            Jass::TimerStart( this.m_timer, rate, true, CallbackFunc( this.OnTick ) );
        }

        void OnTick()
        {
            if ( this.m_magnitude < this.m_magnitudeMax && ActiveArcDisplacements.exists( this.m_sourceHid ) )
            {
                float moveX = Jass::MathPointProjectionX( this.m_srcX, this.m_angle, this.m_magnitude * this.m_step );
                float moveY = Jass::MathPointProjectionY( this.m_srcY, this.m_angle, this.m_magnitude * this.m_step );

                if ( IsAxisReal( moveX, moveY ) )
                {
                    Jass::SetWar3ImagePosition( this.m_source, moveX, moveY );
                }

                float heightMax = this.m_heightMax;
                float hmag = 2.f * Jass::I2R( this.m_magnitude ) * this.m_heightStep - 1.f;
                this.m_magnitude++;
                Jass::SetWar3ImageHeight( this.m_source, ( 1.f - hmag * hmag ) * heightMax + this.m_heightOrig );
            }
            else
            {
                this.Release();
            }
        }

        void Release()
        {
            if ( this.m_timer == nil ) { return; }

            if ( this.m_source != nil )
            {
                Jass::SetWar3ImageHeight( this.m_source, this.m_heightOrig );
                Jass::ResetWar3ImageZ( this.m_source );
            }

            ActiveArcDisplacements.delete( this.m_sourceHid );

            Jass::PauseTimer( this.m_timer );
            Jass::DestroyTimer( this.m_timer );
            this.m_timer = nil;
            this.m_source = nil;
        }
    }

    void DisplaceWithArgs( war3image source, float angle, float dist, float time, float rate, float heightMax )
    {
        if ( source == nil ) { return; }

        uint64 shid = Jass::GetHandleId( source );
        if ( ActiveArcDisplacements.exists( shid ) ) { return; }

        ArcTask( source, shid, angle, dist, time, rate, heightMax );
    }

    class LinearTask
    {
        timer m_timer = nil;
        war3image m_source = nil;
        float m_angle = 0.f;
        float m_step = 0.f;
        float m_decel = 0.f;
        bool m_checkPath = false;
        string m_effMdl = "";

        LinearTask( war3image source, float angle, float dist, float ticks, float rate, bool ignorePathing, string effmdl )
        {
            this.m_source = source;
            this.m_angle = angle;
            this.m_step = 2.f * dist * rate / ticks;
            this.m_decel = this.m_step * rate / ticks;
            this.m_checkPath = !ignorePathing;
            this.m_effMdl = effmdl;

            this.m_timer = Jass::CreateTimer();
            Jass::TimerStart( this.m_timer, rate, true, CallbackFunc( this.OnTick ) );
        }

        void OnTick()
        {
            if ( this.m_source == nil )
            {
                this.Release();
                return;
            }

            float x = Jass::GetWar3ImageX( this.m_source );
            float y = Jass::GetWar3ImageY( this.m_source );
            float moveX = Jass::MathPointProjectionX( x, this.m_angle, this.m_step );
            float moveY = Jass::MathPointProjectionY( y, this.m_angle, this.m_step );
            bool isMove = this.m_checkPath ? !Jass::IsTerrainPathable( moveX, moveY, Jass::PATHING_TYPE_WALKABILITY ) : true;

            if ( this.m_step <= 0.f || !IsAxisReal( moveX, moveY ) || !isMove )
            {
                this.Release();
                return;
            }

            if ( !this.m_effMdl.isEmpty() )
            {
                Jass::DestroyEffect( Jass::AddSpecialEffect( this.m_effMdl, x, y ) );
            }

            Jass::SetWar3ImagePosition( this.m_source, moveX, moveY );
            this.m_step -= this.m_decel;
        }

        void Release()
        {
            if ( this.m_timer == nil ) { return; }

            Jass::PauseTimer( this.m_timer );
            Jass::DestroyTimer( this.m_timer );
            this.m_timer = nil;
            this.m_source = nil;
        }
    }

    void DisplaceLinear
    (
        war3image source,
        float angle,
        float dist,
        float ticks,
        float rate,
        bool destDestr,
        bool ignorePathing,
        string effmdl = LINEAR_MODEL
    )
    {
        if ( source == nil ) { return; }

        LinearTask( source, angle, dist, ticks, rate, ignorePathing, effmdl );
    }

    void Init( string defLinearModel = LINEAR_MODEL )
    {
        LINEAR_MODEL = defLinearModel;
    }
}
