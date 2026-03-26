`timescale 1ns / 1ps

module tb;

reg        clk          = 0;
reg        start        = 0;
reg  [7:0] txin         = 0;
reg        inject_error = 0;
wire [7:0] rxout;
wire       rxdone, txdone, framing_error;
wire       txrx;

integer i    = 0;
integer pass = 0;
integer fail = 0;

top dut (
    .clk          (clk),
    .start        (start),
    .txin         (txin),
    .inject_error (inject_error),
    .tx           (txrx),
    .rx           (txrx),
    .rxout        (rxout),
    .rxdone       (rxdone),
    .txdone       (txdone),
    .framing_error(framing_error)
);

always #5 clk = ~clk;

initial begin
    $display("========================================");
    $display("  UART Testbench - Abhiyant Singh");
    $display("  NIT Silchar, M.Tech VLSI");
    $display("========================================");

    inject_error = 0;
    start        = 0;
    #20;

    $display("\n--- Test 1: Normal Transmission ---");
    for(i = 0; i < 10; i = i+1) begin
        txin = $urandom_range(10, 200);

        @(posedge clk); start = 1;
        @(posedge clk); start = 0;

        @(posedge rxdone);
        #20;

        if(txin == rxout && framing_error == 0) begin
            $display("PASS | Sent=%0d | Rcvd=%0d | FrameErr=%b", txin, rxout, framing_error);
            pass = pass + 1;
        end
        else begin
            $display("FAIL | Sent=%0d | Rcvd=%0d | FrameErr=%b", txin, rxout, framing_error);
            fail = fail + 1;
        end
    end

    $display("\n--- Test 2: Framing Error Injection ---");
    inject_error = 1;
    txin = 8'hA5;

    @(posedge clk); start = 1;
    @(posedge clk); start = 0;

    @(posedge rxdone);
    #20;

    if(framing_error == 1'b1) begin
        $display("PASS | FrameErr=%b correctly detected!", framing_error);
        pass = pass + 1;
    end
    else begin
        $display("FAIL | FrameErr=%b not detected", framing_error);
        fail = fail + 1;
    end

    inject_error = 0;

    $display("\n========================================");
    $display("  PASSED=%0d | FAILED=%0d", pass, fail);
    if(fail == 0)
        $display("  ALL TESTS PASSED!");
    $display("========================================");

    $stop;
end

endmodule
