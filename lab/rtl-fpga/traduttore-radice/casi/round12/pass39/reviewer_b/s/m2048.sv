module t(input logic clk, rst, input logic v, stall, output logic vo, output logic [9:0] cnt);
 localparam N=2048; logic [N:0] vl; assign vl[0]=v;
 for (genvar i=0;i<N;i++) always_ff @(posedge clk) if (rst) vl[i+1]<=0; else if (!stall) vl[i+1] <= vl[i];
 assign vo=vl[N]; always_comb cnt = vl[1]+vl[9]; endmodule