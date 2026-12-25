module s13(input clk, input [7:0] a, b, output logic [7:0] y, z, output logic e);
 property p; @(posedge clk) disable iff (b[7]) a[0] |=> a[1] ##1 a[2]; endproperty logic [7:0] n; initial n = 0; cover property (@(posedge clk) a[0] && b[0]) n <= n + 1; assert property (@(posedge clk) a[3] |-> $past(b[1], 2)) else e <= 1;
 always_ff @(posedge clk) begin y <= $past(a, 3) ^ n; z <= {$rose(a[0]), $fell(b[0]), $stable(a), $changed(b), 4'($countones(a ^ b))}; if (b == 5) e <= 0; end
endmodule
