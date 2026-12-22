namespace Displacer::Unit
{
    table ActiveDisplacements;

    class MoveTask
    {
        timer m_timer = nil;
        unit m_unit = nil;
        uint64 m_unitHid = 0;
        float m_heightOrig = 0.f;
        float m_angle = 0.f;
        float m_step = 0.f;
        float m_heightMax = 0.f;
        float m_heightStep = 0.f;
        float m_srcX = 0.f;
        float m_srcY = 0.f;
        int m_magnitude = 0;
        int m_magnitudeMax = 0;

        MoveTask( unit u, uint64 uhid, float angle, float dist, float time, float rate, float heightMax )
        {
            this.m_unit = u;
            this.m_unitHid = uhid;
            this.m_srcX = Jass::GetUnitX( u );
            this.m_srcY = Jass::GetUnitY( u );
            this.m_magnitudeMax = Jass::R2I( time / rate );
            this.m_magnitude = 0;
            this.m_step = dist / this.m_magnitudeMax;
            this.m_heightStep = 1.f / this.m_magnitudeMax;
            this.m_heightOrig = Jass::GetUnitFlyHeight( u );
            this.m_angle = angle;
            this.m_heightMax = heightMax;

            Jass::SetUnitPathing( u, false );
            ActiveDisplacements.set( uhid, @this );

            this.m_timer = Jass::CreateTimer();
            Jass::TimerStart( this.m_timer, rate, true, CallbackFunc( this.OnTick ) );
        }

        void OnTick()
        {
            if ( this.m_magnitude < this.m_magnitudeMax && ActiveDisplacements.exists( this.m_unitHid ) && Jass::IsUnitAlive( this.m_unit ) )
            {
                float moveX = Jass::MathPointProjectionX( this.m_srcX, this.m_angle, this.m_magnitude * this.m_step );
                float moveY = Jass::MathPointProjectionY( this.m_srcY, this.m_angle, this.m_magnitude * this.m_step );

                if ( IsAxisReal( moveX, moveY ) )
                {
                    SetUnitXY( this.m_unit, moveX, moveY );
                }

                float hmag = 2.f * Jass::I2R( this.m_magnitude ) * this.m_heightStep - 1.f;
                this.m_magnitude++;
                Jass::SetUnitFlyHeight( this.m_unit, ( 1.f - hmag * hmag ) * this.m_heightMax + this.m_heightOrig, 99999.f );
            }
            else
            {
                this.Release();
            }
        }

        void Release()
        {
            if ( this.m_timer == nil ) { return; }

            if ( this.m_unit != nil )
            {
                Jass::SetUnitFlyHeight( this.m_unit, this.m_heightOrig, 99999.f );
                Jass::SetUnitPathing( this.m_unit, true );
            }

            ActiveDisplacements.delete( this.m_unitHid );

            Jass::PauseTimer( this.m_timer );
            Jass::DestroyTimer( this.m_timer );
            this.m_timer = nil;
            this.m_unit = nil;
        }
    }

    void Move( unit u, float angle, float dist, float time, float rate, float heightMax )
    {
        if ( u == nil ) { return; }

        uint64 uhid = Jass::GetHandleId( u );
        if ( ActiveDisplacements.exists( uhid ) ) { return; }

        MoveTask( u, uhid, angle, dist, time, rate, heightMax );
    }

    void Stop( unit u )
    {
        if ( u == nil ) { return; }

        uint64 uhid = Jass::GetHandleId( u );
        MoveTask@ task = null;

        if ( ActiveDisplacements.get( uhid, @task ) && !( task is null ) )
        {
            task.Release();
        }
    }
}
