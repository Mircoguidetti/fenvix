module s30(input clk, input a, b, output logic [1:0] y); // $past/$rose properties used as rtl
 always_ff @(posedge clk) y <= {$rose(a), $past(b, 2)}; endmodule
