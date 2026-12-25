module t(input clk, input [7:0] a, input [63:0] b, output logic [7:0] p, output logic [7:0] q2);
 // verilator lint_off UNOPTFLAT
 logic [8:0] r; assign r[8] = ^b[51:48];
 always_comb begin r[7:0]='0; if (r[8]) r[7:0]=8'h5A; end
 assign p=r[7:0];
 logic [7:0] ub[3]; assign ub[2]=a;
 always_comb begin ub[0]='0; ub[1]=~ub[2]; if (ub[2][0]) ub[0]=8'hA5; end
 assign q2=ub[0]^ub[1];
endmodule
