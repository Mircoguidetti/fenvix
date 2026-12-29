module t(CLK, RST_N, D_IN, ENQ, DEQ, CLR, FULL_N, EMPTY_N, D_OUT);
 parameter width = 8; parameter guarded = 1; input CLK, RST_N, ENQ, DEQ, CLR; input [width-1:0] D_IN; output FULL_N, EMPTY_N; output [width-1:0] D_OUT;
 reg full_reg, empty_reg; reg [width-1:0] data0_reg, data1_reg; assign FULL_N = full_reg; assign EMPTY_N = empty_reg; assign D_OUT = data0_reg;
 wire d0di = (ENQ && ! empty_reg) || (ENQ && DEQ && full_reg); wire d0d1 = DEQ && ! full_reg; wire d0h = ((! DEQ) && (! ENQ)) || (!DEQ && empty_reg) || (!ENQ && full_reg); wire d1di = ENQ & empty_reg;
`ifndef BSV_NO_INITIAL_BLOCKS
 initial begin data0_reg = {((width + 1)/2) {2'b10}}; data1_reg = {((width + 1)/2) {2'b10}}; empty_reg = 1'b0; full_reg = 1'b1; end
`endif
 always@(posedge CLK or negedge RST_N) if (RST_N == 1'b0) begin empty_reg <= 1'b0; full_reg <= 1'b1; end else if (CLR) begin empty_reg <= 1'b0; full_reg <= 1'b1; end else if (ENQ && !DEQ) begin empty_reg <= 1'b1; full_reg <= !empty_reg; end else if (DEQ && !ENQ) begin full_reg <= 1'b1; empty_reg <= !full_reg; end
 always@(posedge CLK) begin data0_reg <= {width{d0di}} & D_IN | {width{d0d1}} & data1_reg | {width{d0h}} & data0_reg; data1_reg <= d1di ? D_IN : data1_reg; end
 always@(posedge CLK) begin : error_checks reg deqerror, enqerror; deqerror = 0; enqerror = 0; if (RST_N) begin if (!empty_reg && DEQ) begin deqerror = 1; $display("Warning %m"); end if (!full_reg && ENQ && (!DEQ || guarded)) enqerror = 1; end end
endmodule
