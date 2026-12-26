// pa5 stable multi bit
module t(input clk, input signed [7:0] a, output logic [2:0] g, h); logic [7:0] q1; always_ff @(posedge clk) begin g <= {$stable(a), $rose(a), $fell(a)}; q1 <= a ; h <= {a==q1, a[0] & !q1[0], !a[0] & q1[0]}; end endmodule
