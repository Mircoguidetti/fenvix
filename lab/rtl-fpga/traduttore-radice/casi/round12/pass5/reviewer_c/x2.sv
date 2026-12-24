module x2(input clk, input [7:0] len, input [7:0] d, input we, output logic [7:0] sum);
  logic [7:0] mem [0:255];
  always_ff @(posedge clk) begin
    if (we) mem[len] <= d;
    begin logic [7:0] s; s = 0; for (int i = 0; i < len; i++) s = s + mem[i]; sum <= s; end
  end
endmodule
