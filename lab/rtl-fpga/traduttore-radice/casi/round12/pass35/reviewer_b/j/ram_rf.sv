module ram_rf(input logic clk, input logic we, input logic [9:0] wa, ra, input logic [15:0] d, output logic [15:0] q);
  logic [15:0] m [0:1023];
  always_ff @(posedge clk) begin
    if (we) m[wa] <= d;
    q <= m[ra];
  end
endmodule
