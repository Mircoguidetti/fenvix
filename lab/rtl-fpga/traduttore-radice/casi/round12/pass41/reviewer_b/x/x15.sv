module x15(input logic clk, input logic [7:0] a, output logic [7:0] y); struct {logic [7:0] u; logic v;} s; always_ff @(posedge clk) begin s.u <= a; s.v <= a[0]; end assign y = s.v ? s.u : '0;
endmodule
