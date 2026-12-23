module memfn(input logic clk, input logic [2:0] i, input logic we, input logic [7:0] d, output logic [7:0] q);
  logic [7:0] m [0:7]; function automatic logic [7:0] rd(input logic [2:0] k); return m[k]; endfunction
  always_ff @(posedge clk) begin if (we) m[i] <= d; q <= rd(d[2:0]); end
endmodule
