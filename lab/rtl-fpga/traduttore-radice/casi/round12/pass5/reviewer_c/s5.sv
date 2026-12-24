module s5(input clk, input [9:0] len, input [7:0] d [0:63], output logic [15:0] sum, output logic [63:0] keep);
  always_ff @(posedge clk) begin
    logic [15:0] t; t = 0; keep <= 0;
    for (int i = 0; i < 64; i++) if (i < len) begin t += d[i]; keep[i] <= 1; end
    sum <= t;
  end
endmodule
