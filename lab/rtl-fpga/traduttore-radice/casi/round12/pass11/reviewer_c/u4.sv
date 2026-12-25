module unit #(parameter W = 4) (input signed [W-1:0] a, input signed [W-1:0] b, input [1:0] op, output logic signed [31:0] y);
  always_comb case (op)
    0: y = $signed({a, {(32-W){1'b0}}}) / 32'(b);
    1: y = 32'(a) * 32'(b) + 32'sd5;
    2: y = (a > b) ? 32'(a) - 32'(b) : 32'(b) - 32'(a);
    default: y = {{(32-W){1'b0}}, a ^ b} | 32'h100;
  endcase
endmodule
module ratio #(parameter [7:0] OFF = 0) (input clk, input [7:0] d, output logic [31:0] y);
  always_ff @(posedge clk) y <= (d + OFF) / d;
endmodule
module u4(input clk, input signed [3:0] a, b, input signed [11:0] c, e, input [1:0] op, input [7:0] d, output logic [31:0] y, z, output logic [7:0] r);
  logic [31:0] ty, tz, q;
  unit #(4) small_one(.a(a), .b(b), .op(op), .y(ty));
  unit #(12) large_one(.a(c), .b(e), .op(op), .y(tz));
  ratio #(0) half(clk, d, q);   // (d + 0) / d: a NOTE that is only about -O0
  assign y = ty ^ q, z = tz ^ q;
  logic [4:0] i;
  always_ff @(posedge clk) begin i = 0; while (i != {1'b0, r[3:0]}) begin i = i + 5'd1; r[3:0] <= r[3:0] + 4'd1; end if (i == 0) r <= d; end
endmodule
