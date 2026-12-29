module t(input logic clk, v, output logic vo);
 localparam N=128; logic [N:1] r; wire [N:0] vl = {r, v};
 always_ff @(posedge clk) r <= vl[N-1:0];
 assign vo=vl[N]; endmodule
