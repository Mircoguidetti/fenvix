module ff6(input clk, input [7:0] a, output logic [7:0] y, z); wire dbg = 0; wire on = 1;
 always @(posedge clk) if (dbg) $strobe("%d", a); always @(posedge clk) begin if (dbg) z <= $random; else z <= a; if (dbg) $display("%t", $time); end
 always_ff @(posedge clk or posedge on) if (on) y <= 3; else y <= a; endmodule
