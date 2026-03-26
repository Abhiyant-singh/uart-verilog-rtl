`timescale 1ns / 1ps

module top(
    input clk,
    input start,
    input [7:0] txin,
    input inject_error,
    output reg tx,
    input rx,
    output [7:0] rxout,
    output rxdone, txdone, framing_error
);

parameter clk_value  = 100_000;
parameter baud       = 9600;
parameter wait_count = clk_value / baud;

parameter idle  = 0, send  = 1, check = 2;
parameter ridle = 0, rwait = 1, recv  = 2;

reg bitDone = 0;
integer count = 0;
reg [1:0] state = idle;

always@(posedge clk)
begin
    if(state == idle)
        count <= 0;
    else begin
        if(count == wait_count) begin
            bitDone <= 1'b1;
            count   <= 0;
        end
        else begin
            count   <= count + 1;
            bitDone <= 1'b0;
        end
    end
end

reg [9:0] txData   = 0;
integer   bitIndex = 0;
reg [9:0] shifttx  = 0;

always@(posedge clk)
begin
    case(state)
        idle: begin
            tx       <= 1'b1;
            txData   <= 0;
            bitIndex <= 0;
            shifttx  <= 0;
            if(start == 1'b1) begin
                txData <= {1'b1, txin, 1'b0};
                state  <= send;
            end
        end

        send: begin
            tx      <= txData[bitIndex];
            state   <= check;
            shifttx <= {txData[bitIndex], shifttx[9:1]};
        end

        check: begin
            if(bitIndex <= 9) begin
                if(bitDone == 1'b1) begin
                    state    <= send;
                    bitIndex <= bitIndex + 1;
                end
            end
            else begin
                state    <= idle;
                bitIndex <= 0;
            end
        end

        default: state <= idle;
    endcase
end

assign txdone = (bitIndex == 9 && bitDone == 1'b1) ? 1'b1 : 1'b0;

integer   rcount = 0;
integer   rindex = 0;
reg [1:0] rstate = 0;
reg [9:0] rxdata = 0;

always@(posedge clk)
begin
    case(rstate)
        ridle: begin
            rxdata <= 0;
            rindex <= 0;
            rcount <= 0;
            if(rx == 1'b0)
                rstate <= rwait;
        end

        rwait: begin
            if(rcount < wait_count / 2) begin
                rcount <= rcount + 1;
                rstate <= rwait;
            end
            else begin
                rcount <= 0;
                rstate <= recv;
                rxdata <= {(inject_error && rindex == 9) ? 1'b0 : rx, rxdata[9:1]};
            end
        end

        recv: begin
            if(rindex <= 9) begin
                if(bitDone == 1'b1) begin
                    rindex <= rindex + 1;
                    rstate <= rwait;
                end
            end
            else begin
                rstate <= ridle;
                rindex <= 0;
            end
        end

        default: rstate <= ridle;
    endcase
end

assign rxout  = rxdata[8:1];
assign rxdone = (rindex == 9 && bitDone == 1'b1) ? 1'b1 : 1'b0;

reg framing_error_reg = 0;
always@(posedge clk) begin
    if(rstate == ridle)
        framing_error_reg <= 0;
    else if(rindex == 9 && bitDone == 1'b1)
        framing_error_reg <= (rxdata[9] != 1'b1);
end
assign framing_error = framing_error_reg;

endmodule
