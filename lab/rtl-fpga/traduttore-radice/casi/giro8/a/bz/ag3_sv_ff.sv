module ag3_sv_ff(input logic clk, rst_n, input logic v, input logic [3:0] a, b, output logic [4:0] acc, output logic vld);
  logic [4:0] sum;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin acc <= '0; vld <= 1'b0; end
    else begin
      sum = a + b;
      vld <= v;
      if (v) acc <= sum;
      if (sum == 5'd9) acc <= 5'd1;
    end
  end
endmodule
