module t(input logic clk, rst, input logic v, stall, output logic vo, output logic [9:0] cnt);
 localparam N=2048; logic [N:1] r; wire [N:0] vl={r,v};
 for (genvar i=0;i<N;i++) always_ff @(posedge clk) if (rst) r[i+1]<=0; else if (!stall) r[i+1] <= vl[i];
 assign vo=vl[N]; always_comb cnt = vl[1]+vl[9]; endmodule
