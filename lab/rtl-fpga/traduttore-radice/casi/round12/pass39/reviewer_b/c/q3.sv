module t(input logic clk, input logic [31:0] d, output logic [31:0] q);
 localparam N=4; logic [N*32-1:0] p;
 always_ff @(posedge clk) begin p <= {p[(N-1)*32-1:0], d}; end
 assign q = p[N*32-1 -: 32]; endmodule
