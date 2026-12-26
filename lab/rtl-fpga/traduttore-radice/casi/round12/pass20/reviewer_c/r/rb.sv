module c #(parameter logic [15:0] P = 0)(output [15:0] o); assign o = P; endmodule
module t_rb(input clk, input a, output [31:0] o); localparam [7:0] K = 200; for (genvar i=0;i<2;i++) begin : g c #(.P(K + 8'd100)) u(o[16*i +: 16]); end endmodule
