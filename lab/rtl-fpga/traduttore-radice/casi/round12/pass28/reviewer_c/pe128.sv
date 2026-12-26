module pe #(parameter ID = 0)(input clk, input [31:0] x, y, output logic [31:0] q);
  logic [31:0] s, r;
  function automatic logic [7:0] sb(input logic [7:0] v); return {v[6:0], v[7]} ^ {v[3:0], v[7:4]} ^ 8'h63; endfunction
  always_comb begin
    s[7:0]   = sb(x[7:0])   ^ y[31:24];
    s[15:8]  = sb(x[15:8])  ^ y[23:16];
    s[23:16] = sb(x[23:16]) + y[15:8];
    s[31:24] = sb(x[31:24]) - y[7:0];
    if (s[3:0] == ID[3:0]) s[15:12] = s[19:16] ^ ID[7:4];
  end
  always_ff @(posedge clk) begin r <= {s[15:0], s[31:16]}; q <= {r[30:0], r[31]} + ID; end
endmodule
module top(input clk, input [31:0] x, output [31:0] o);
  wire [31:0] w [129]; assign w[0] = x;
  for (genvar g = 0; g < 128; g++) begin : k pe #(.ID(g)) u(clk, w[g], x, w[g+1]); end
  assign o = w[128];
endmodule
