`timescale 1 ns / 1 ps
(* CORE_GENERATION_INFO="x" *) module r2(ap_clk,ap_rst,ap_start,ap_done,ap_idle,ap_ready,x_address0,x_ce0,x_q0,k,ap_return);
parameter ap_ST_fsm_state1=4'd1; parameter ap_ST_fsm_pp0_stage0=4'd2; parameter ap_ST_fsm_state5=4'd4; parameter ap_ST_fsm_state6=4'd8;
input ap_clk,ap_rst,ap_start; output ap_done,ap_idle,ap_ready; output [4:0] x_address0; output x_ce0; input [15:0] x_q0; input [15:0] k; output [31:0] ap_return; reg ap_done,ap_idle,ap_ready,x_ce0;
(* fsm_encoding="none" *) reg [3:0] ap_CS_fsm; wire ap_CS_fsm_state1; reg [5:0] i_reg_90; reg signed [31:0] acc; wire [0:0] exitcond_fu; reg [0:0] exitcond_reg,exitcond_pp1; reg ap_enable_reg_pp0_iter0=1'b0,ap_enable_reg_pp0_iter1=1'b0,ap_enable_reg_pp0_iter2=1'b0; reg [3:0] ap_NS_fsm; wire signed [15:0] m0,m1; (* use_dsp48="yes" *) reg signed [31:0] mreg; wire ap_block; assign ap_block=1'b0;
initial begin #0 ap_CS_fsm=4'd1; #0 ap_enable_reg_pp0_iter0=1'b0; end
always @(posedge ap_clk) begin if(ap_rst==1'b1) ap_CS_fsm<=ap_ST_fsm_state1; else ap_CS_fsm<=ap_NS_fsm; end
always @(posedge ap_clk) begin if(ap_rst==1'b1) begin ap_enable_reg_pp0_iter0<=1'b0; ap_enable_reg_pp0_iter1<=0; ap_enable_reg_pp0_iter2<=0; end else begin if((exitcond_fu==1'd1)&&(ap_CS_fsm[1])) ap_enable_reg_pp0_iter0<=1'b0; else if(ap_CS_fsm_state1&&ap_start) ap_enable_reg_pp0_iter0<=1'b1; ap_enable_reg_pp0_iter1<=ap_enable_reg_pp0_iter0; ap_enable_reg_pp0_iter2<=ap_enable_reg_pp0_iter1; end end
always @(posedge ap_clk) begin if((ap_CS_fsm_state1==1'b1)&&(ap_start==1'b1)) begin i_reg_90<=6'd0; acc<=0; end else begin if((exitcond_fu==1'd0)&&(ap_enable_reg_pp0_iter0==1'b1)&&ap_CS_fsm[1]) i_reg_90<=i_reg_90+6'd1; if((exitcond_pp1==1'd0)&&(ap_enable_reg_pp0_iter2==1'b1)) acc<=$signed(mreg)+$signed(acc); end end
always @(posedge ap_clk) begin mreg<=m0*m1; exitcond_reg<=exitcond_fu; exitcond_pp1<=exitcond_reg; end
always @(*) begin case(ap_CS_fsm) ap_ST_fsm_state1: if(ap_start) ap_NS_fsm=ap_ST_fsm_pp0_stage0; else ap_NS_fsm=ap_ST_fsm_state1; ap_ST_fsm_pp0_stage0: if(exitcond_fu==1'b1&&ap_enable_reg_pp0_iter1==0) ap_NS_fsm=ap_ST_fsm_state5; else ap_NS_fsm=ap_ST_fsm_pp0_stage0; ap_ST_fsm_state5: ap_NS_fsm=ap_ST_fsm_state6; ap_ST_fsm_state6: ap_NS_fsm=ap_ST_fsm_state1; default: ap_NS_fsm='bx; endcase end
always @(*) begin if(ap_CS_fsm[3]) ap_done=1'b1; else ap_done=1'b0; ap_ready=ap_done; if(~ap_start&ap_CS_fsm_state1) ap_idle=1; else ap_idle=0; if(ap_CS_fsm[1]&ap_enable_reg_pp0_iter0) x_ce0=1; else x_ce0=0; end
assign ap_CS_fsm_state1=ap_CS_fsm[32'd0]; assign exitcond_fu=((i_reg_90==6'd32)?1'b1:1'b0); assign x_address0=i_reg_90[4:0]; assign m0=x_q0; assign m1=k; assign ap_return=acc;
endmodule
