`timescale 1ns/1ps

module tb_debouncerlite;

    parameter N = 5;
    parameter CLK_NS = 10;

    reg clk;
    reg rst_n;
    reg noisy_in;
    wire debounced;

    // DUT
    debouncerlite #(.N(N)) dut (
        .clk(clk),
        .rst_n(rst_n),
        .noisy_in(noisy_in),
        .debounced(debounced)
    );

    // Clock generation
    initial clk = 0;
    always #(CLK_NS/2) clk = ~clk;

    // Dump waveform
    initial begin
        $dumpfile("debouncerlite.vcd");
        $dumpvars(0,tb_debouncerlite);
    end

    // Wait helper
    task wait_cycles;
        input integer c;
        integer i;
        begin
            for(i=0;i<c;i=i+1)
                @(posedge clk);
        end
    endtask

    // Hold one level
    task drive_level;
        input level;
        input integer cycles;
        begin
            noisy_in = level;
            wait_cycles(cycles);
        end
    endtask

    // Bounce HIGH
    task bounce_high;
        begin
            noisy_in=1; @(posedge clk);
            noisy_in=0; @(posedge clk);
            noisy_in=1; @(posedge clk);
            noisy_in=0; @(posedge clk);
            noisy_in=1; @(posedge clk);
        end
    endtask

    // Bounce LOW
    task bounce_low;
        begin
            noisy_in=0; @(posedge clk);
            noisy_in=1; @(posedge clk);
            noisy_in=0; @(posedge clk);
            noisy_in=1; @(posedge clk);
            noisy_in=0; @(posedge clk);
            noisy_in=0; @(posedge clk);
        end
    endtask

    integer tests;

    initial begin

        tests = 0;
        noisy_in = 0;
        rst_n = 0;

        wait_cycles(4);

        rst_n = 1;

        wait_cycles(2);

        $display("CASE1 : Short glitch");
        drive_level(1,N-3);
        drive_level(0,5);

        $display("CASE2 : N-1 High");
        drive_level(1,N-1);
        drive_level(0,6);

        $display("CASE3 : Bounce High");
        bounce_high();
        drive_level(1,N+5);

        $display("CASE4 : Bounce Low");
        bounce_low();
        drive_level(0,N+5);

        $display("CASE5 : Spikes");
        repeat(4)
        begin
            drive_level(1,1);
            drive_level(0,3);
        end

        $display("CASE6 : Clean Press");
        drive_level(1,N+8);

        $display("CASE7 : Clean Release");
        drive_level(0,N+8);

        $display("CASE8 : Rapid Toggle");
        repeat(20)
        begin
            noisy_in = ~noisy_in;
            @(posedge clk);
        end

        drive_level(0,5);

        $display("CASE9 : Two Presses");
        drive_level(1,N+5);
        drive_level(0,N+5);
        drive_level(1,N+5);

        $display("CASE10 : Two Releases");
        drive_level(0,N+5);
        drive_level(1,N-2);
        drive_level(0,N+5);

        $display("CASE11 : Reset");
        drive_level(1,N+3);

        rst_n=0;
        @(posedge clk);

        rst_n=1;

        drive_level(0,6);

        $display("CASE12 : Post Reset");
        drive_level(1,N+5);

        wait_cycles(5);

        $display("Simulation Completed");

        $finish;

    end

endmodule