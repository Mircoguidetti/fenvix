module ah3_sv(input logic clk, rst_n, input logic v, clr, input logic [3:0] a, b, output logic [4:0] acc, output logic vld);
  logic z;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin acc <= '0; vld <= 1'b0; end
    else begin
      z = (a == b);
      if (v) acc <= acc + a;
      if (clr) acc <= '0;
      vld <= z;
    end
  end
endmodule
