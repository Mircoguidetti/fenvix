class c; static task sw(input logic [7:0] a, output logic [7:0] q); for (int i = 0; i < 8; i++) q[i] = a[7-i]; endtask endclass
module n9(input clk, input [7:0] d, output logic [7:0] y); always_comb c::sw(d, y); endmodule
