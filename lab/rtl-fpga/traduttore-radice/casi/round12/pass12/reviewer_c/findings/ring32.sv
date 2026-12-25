module ring32_pe(input clk, input [15:0] west, x, input en, output logic [15:0] east);
  // one element: accumulates, scales by a coefficient that it takes from its neighbour
  logic [15:0] acc, den, num, q; logic [15:0] buffer [4]; logic [1:0] wp;
  always_ff @(posedge clk) if (en) begin
    buffer[wp] <= west; wp <= wp + 1; acc <= acc + west * x; num <= acc ^ buffer[wp]; den <= buffer[wp + 2'd1] + x;
    q <= num / den; east <= q + west;
  end
endmodule
module ring32(input clk, input [15:0] x, input [31:0] en, output [15:0] y);
  wire [15:0] w [33];
  assign w[0] = w[32] ^ x; assign y = w[32];
  for (genvar i = 0; i < 32; i++) begin : g ring32_pe u(.clk, .west(w[i]), .x(x), .en(en[i]), .east(w[i+1])); end
endmodule
