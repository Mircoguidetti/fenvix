
module tr14(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [7:0] z; always_comb begin {<<{z}}=a[7:0]; y=z; end assign e={a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; endmodule 
