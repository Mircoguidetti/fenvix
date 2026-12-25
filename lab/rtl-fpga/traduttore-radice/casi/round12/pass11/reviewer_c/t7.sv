module ratio #(parameter [7:0] M = 0, parameter S = 1) (input clk, input [7:0] d, e, a, output logic [7:0] y0, y1, y2, y3, y4);
  always_ff @(posedge clk) begin
    y0 <= {a[3:0], 4'd0} | d / (d ^ M);
    y1 <= {d[7:4], d[3:0]} / (d ^ M);
    y2 <= (d | M) / (S ? d : e);
    y3 <= d[7:0] / ~(~(d ^ M));
    y4 <= (d << M) / d[7:0];
  end
endmodule
module t7(input clk, input [7:0] d, e, a, output [7:0] y0, y1, y2, y3, y4, z0, z1, z2, z3, z4);
  ratio #(0, 1) one(clk, d, e, a, y0, y1, y2, y3, y4);
  ratio #(3, 0) two(clk, d, e, a, z0, z1, z2, z3, z4);
endmodule
