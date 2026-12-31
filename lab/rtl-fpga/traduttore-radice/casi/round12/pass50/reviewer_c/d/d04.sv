// as a Bluespec compiler writes it: BSV_ASSIGNMENT_DELAY, RST_N, initial with 'hAAAA, wires with $EN and D_IN, muxes by ands, foreign tasks
`define BSV_ASSIGNMENT_DELAY
`define BSV_RESET_VALUE 1'b0
`define BSV_RESET_EDGE negedge
module FIFO2(CLK, RST, D_IN, ENQ, FULL_N, D_OUT, DEQ, EMPTY_N, CLR); parameter width = 1; parameter guarded = 1'b1; input CLK, RST; input [width-1:0] D_IN; input ENQ, DEQ, CLR; output FULL_N; output EMPTY_N; output [width-1:0] D_OUT;
 reg full_reg; reg empty_reg; reg [width-1:0] data0_reg; reg [width-1:0] data1_reg; assign FULL_N = full_reg; assign EMPTY_N = empty_reg; assign D_OUT = data0_reg;
 wire d0di = (ENQ && ! empty_reg) || (ENQ && DEQ && full_reg); wire d0d1 = DEQ && ! full_reg; wire d0h = ((! DEQ) && (! ENQ)) || (!DEQ && empty_reg) || (!ENQ && full_reg); wire d1di = ENQ & empty_reg;
`ifdef BSV_NO_INITIAL_BLOCKS
`else
 initial begin data0_reg = {((width + 1)/2) {2'b10}}; data1_reg = {((width + 1)/2) {2'b10}}; empty_reg = 1'b0; full_reg = 1'b1; end
`endif
 always@(posedge CLK) begin if (RST == `BSV_RESET_VALUE) begin empty_reg <= `BSV_ASSIGNMENT_DELAY 1'b0; full_reg <= `BSV_ASSIGNMENT_DELAY 1'b1; end else begin if (CLR) begin empty_reg <= `BSV_ASSIGNMENT_DELAY 1'b0; full_reg <= `BSV_ASSIGNMENT_DELAY 1'b1; end else if (ENQ && ! DEQ) begin empty_reg <= `BSV_ASSIGNMENT_DELAY 1'b1; full_reg <= `BSV_ASSIGNMENT_DELAY ! empty_reg; end else if (DEQ && ! ENQ) begin full_reg <= `BSV_ASSIGNMENT_DELAY 1'b1; empty_reg <= `BSV_ASSIGNMENT_DELAY ! full_reg; end end end
 always@(posedge CLK) begin data0_reg <= `BSV_ASSIGNMENT_DELAY {width{d0di}} & D_IN | {width{d0d1}} & data1_reg | {width{d0h}} & data0_reg; data1_reg <= `BSV_ASSIGNMENT_DELAY d1di ? D_IN : data1_reg ; end
 always@(posedge CLK) begin: error_checks reg deqerror, enqerror; deqerror = 0; enqerror = 0; if (RST == ! `BSV_RESET_VALUE) begin if (! empty_reg && DEQ) begin deqerror = 1; $display("Warning: FIFO2: %m -- Dequeuing from empty fifo"); end if (! full_reg && ENQ && (!DEQ || guarded)) begin enqerror = 1; $display("Warning: FIFO2: %m -- Enqueuing to a full fifo"); end end end
endmodule
module RegFile(CLK, ADDR_IN, D_IN, WE, ADDR_1, D_OUT_1, ADDR_2, D_OUT_2); parameter addr_width = 1; parameter data_width = 1; parameter lo = 0; parameter hi = 1; input CLK; input [addr_width-1:0] ADDR_IN; input [data_width-1:0] D_IN; input WE; input [addr_width-1:0] ADDR_1, ADDR_2; output [data_width-1:0] D_OUT_1, D_OUT_2; reg [data_width-1:0] arr[lo:hi];
 always@(posedge CLK) begin if (WE) arr[ADDR_IN] <= `BSV_ASSIGNMENT_DELAY D_IN; end assign D_OUT_1 = arr[ADDR_1]; assign D_OUT_2 = arr[ADDR_2]; endmodule
module d04(CLK, RST_N, put_x, EN_put, RDY_put, EN_get, get, RDY_get, cfg_a, cfg_d, EN_cfg); input CLK; input RST_N; input [63:0] put_x; input EN_put; output RDY_put; input EN_get; output [63:0] get; output RDY_get; input [4:0] cfg_a; input [31:0] cfg_d; input EN_cfg;
 reg [31:0] CASE_x; reg [63:0] acc; wire [63:0] acc$D_IN; wire acc$EN; reg [4:0] idx; wire [4:0] idx$D_IN; wire idx$EN; reg busy; wire busy$D_IN, busy$EN; wire [63:0] f$D_IN, f$D_OUT, o$D_IN; wire f$ENQ, f$DEQ, f$FULL_N, f$EMPTY_N, o$ENQ, o$FULL_N; wire [31:0] rf$D_OUT_1, rf$D_OUT_2; wire CAN_FIRE_RL_step, WILL_FIRE_RL_step, WILL_FIRE_RL_done; wire MUX_acc$write_1__SEL_1; wire [63:0] MUX_acc$write_1__VAL_1, MUX_acc$write_1__VAL_2; wire [31:0] SEXT__q1;
 assign RDY_put = f$FULL_N ; assign f$D_IN = put_x; assign f$ENQ = EN_put && f$FULL_N; FIFO2 #(.width(32'd64), .guarded(1'd1)) f(.RST(RST_N), .CLK(CLK), .D_IN(f$D_IN), .ENQ(f$ENQ), .DEQ(f$DEQ), .CLR(1'd0), .D_OUT(f$D_OUT), .FULL_N(f$FULL_N), .EMPTY_N(f$EMPTY_N));
 FIFO2 #(.width(32'd64), .guarded(1'd1)) o(.RST(RST_N), .CLK(CLK), .D_IN(acc), .ENQ(o$ENQ), .DEQ(EN_get && RDY_get), .CLR(1'd0), .D_OUT(get), .FULL_N(o$FULL_N), .EMPTY_N(RDY_get)); RegFile #(.addr_width(32'd5), .data_width(32'd32), .lo(5'd0), .hi(5'd31)) rf(.CLK(CLK), .ADDR_1(idx), .ADDR_2(idx ^ 5'd1), .ADDR_IN(cfg_a), .D_IN(cfg_d), .WE(EN_cfg), .D_OUT_1(rf$D_OUT_1), .D_OUT_2(rf$D_OUT_2));
 assign CAN_FIRE_RL_step = f$EMPTY_N && idx != 5'd31 ; assign WILL_FIRE_RL_step = CAN_FIRE_RL_step ; assign WILL_FIRE_RL_done = o$FULL_N && idx == 5'd31; assign o$ENQ = WILL_FIRE_RL_done; assign f$DEQ = WILL_FIRE_RL_step && idx[1:0] == 2'd2;
 assign MUX_acc$write_1__SEL_1 = WILL_FIRE_RL_step && idx[0]; assign SEXT__q1 = { {16{f$D_OUT[15]}}, f$D_OUT[15:0] }; assign MUX_acc$write_1__VAL_1 = acc + { {32{rf$D_OUT_1[31]}}, rf$D_OUT_1 } * { 32'd0, CASE_x }; assign MUX_acc$write_1__VAL_2 = acc ^ { SEXT__q1, rf$D_OUT_2 };
 always@(f$D_OUT or idx) begin case (idx[2:1]) 2'd0: CASE_x = f$D_OUT[31:0]; 2'd1: CASE_x = f$D_OUT[63:32]; 2'd2: CASE_x = f$D_OUT[47:16]; 2'd3: CASE_x = 32'hAAAAAAAA; endcase end
 assign acc$D_IN = MUX_acc$write_1__SEL_1 ? MUX_acc$write_1__VAL_1 : WILL_FIRE_RL_done ? 64'd0 : MUX_acc$write_1__VAL_2; assign acc$EN = WILL_FIRE_RL_step || WILL_FIRE_RL_done; assign idx$D_IN = WILL_FIRE_RL_done ? 5'd0 : idx + 5'd1; assign idx$EN = acc$EN; assign busy$D_IN = !busy; assign busy$EN = EN_cfg;
 always@(posedge CLK) begin if (RST_N == `BSV_RESET_VALUE) begin acc <= `BSV_ASSIGNMENT_DELAY 64'd0; idx <= `BSV_ASSIGNMENT_DELAY 5'd0; busy <= `BSV_ASSIGNMENT_DELAY 1'd0; end else begin if (acc$EN) acc <= `BSV_ASSIGNMENT_DELAY acc$D_IN; if (idx$EN) idx <= `BSV_ASSIGNMENT_DELAY idx$D_IN; if (busy$EN) busy <= `BSV_ASSIGNMENT_DELAY busy$D_IN; end end
 `ifdef BSV_NO_INITIAL_BLOCKS
 `else
 initial begin acc = 64'hAAAAAAAAAAAAAAAA; busy = 1'h0; idx = 5'h0A; end
 `endif
 always@(negedge CLK) begin #0; if (RST_N != `BSV_RESET_VALUE) if (WILL_FIRE_RL_done) $write("done %d", acc); end
endmodule
