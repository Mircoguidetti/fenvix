module f8(input clk, input [1:0] we, input [1:0][4:0] ix, input [1:0] d, output [31:0] o);
  logic [31:0] v; // two write ports, two processes, one vector
  always_ff @(posedge clk) if (we[0]) v[ix[0]] <= d[0];
  always_ff @(posedge clk) if (we[1]) v[ix[1]] <= d[1];
  assign o = v;
endmodule
