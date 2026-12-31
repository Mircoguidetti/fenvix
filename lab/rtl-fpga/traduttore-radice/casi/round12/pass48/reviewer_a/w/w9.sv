module t(input logic clk, rst, input logic [7:0] a, output logic [7:0] y);
(* keep = "true" *) logic [7:0] q; // synopsys translate_off
 initial q = 8'h3; // synopsys translate_on
 always_ff @(posedge clk) q <= a; assign y = q; `ifdef SIM initial $finish; `endif
endmodule
