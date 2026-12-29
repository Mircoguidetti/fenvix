module t(input logic clk, v, output logic vo);
 localparam N=127; logic [N:0] vl; assign vl[0]=v;
 always_ff @(posedge clk) vl[N:1] <= vl[N-1:0];
 assign vo=vl[N]; endmodule
