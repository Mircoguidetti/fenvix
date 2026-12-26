interface bus; logic [7:0] d; endinterface
module src(bus b, input [7:0] a); assign b.d = a; endmodule
module t_ifarr(input clk, input [31:0] a, output logic [7:0] o); bus b[4](); for (genvar i=0;i<4;i++) src s(b[i], a[8*i +: 8]); logic [7:0] x[4]; for (genvar i=0;i<4;i++) assign x[i]=b[i].d; always_ff @(posedge clk) o <= x[a[1:0]] - x[3]; endmodule
