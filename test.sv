`timescale 1ns/1ps
module test;
    logic clk;
    logic rst;
    logic enable;
    logic [7:0] increment;
    logic load_phase;
    logic [7:0] phase_in;
    logic [7:0] phase;
    logic [7:0] amplitude;
    dds_wave_generator dut(.*);
    integer csv, cycle=0, checks=0, i;
    task tick;
        begin
            #4; clk=1; #1; cycle=cycle+1;
            $fwrite(csv,"%0d,%0h,%0h,%0h,%0h,%0h,%0h\n",cycle,enable,increment,load_phase,phase_in,phase,amplitude);
            #4; clk=0; #1;
        end
    endtask
    task check(input logic passed, input string message);
        begin
            checks=checks+1;
            if(passed !== 1'b1) $fatal(1,"Cycle %0d: %s",cycle,message);
        end
    endtask
integer expected, amplitude_error;
real angle;
    initial begin
        $dumpfile("build/trace.vcd"); $dumpvars(0,test);
        csv=$fopen("build/samples.csv","w");
        if(!csv) $fatal(1,"Cannot open sample file");
        $fdisplay(csv,"cycle,enable,increment,load_phase,phase_in,phase,amplitude");
        clk=0; rst=1; enable=0; increment=0; load_phase=0; phase_in=0;
        tick; rst=0;
        enable=1; increment=0; repeat(16) tick;
        check(phase==0 && amplitude==128,"zero step");
        increment=16;
        for(i=1;i<=16;i=i+1) begin
            tick;
            angle=6.283185307179586*(i%16)/16.0;
            expected=$rtoi(127.5+127.5*$sin(angle)+0.5);
            amplitude_error = $signed({1'b0,amplitude}) - expected;
            check(phase==(i*16)%256 && amplitude_error>=-1 && amplitude_error<=1,"sine reference");
            if (i==12) check(amplitude==0,"exact trough amplitude");
        end
        phase_in=250; load_phase=1; tick; load_phase=0; increment=10; tick;
        check(phase==4 && amplitude==128,"wrap from 250 to 4");
        enable=0; tick; check(phase==4,"disabled hold");
        $display("PASS: %0d checks, %0d clock edges",checks,cycle);
        $fclose(csv); $finish;
    end
    initial begin #1000000; $fatal(1,"Testbench timeout"); end
endmodule
