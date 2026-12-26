module c #(parameter logic [15:0] P = 0)(output [15:0] o); assign o = P; endmodule
module t_nar8(input clk, input a, output [63:0] o); localparam [7:0] K = 200; genvar i; for (i=0;i<4;i=i+1) begin : g c #(.P(K + 8'(i*20))) u(o[16*i +: 16]); end endmodule
