interface b #(parameter logic [15:0] P = 0); wire [15:0] v = P; endinterface
module t_nar9(input clk, input a, output [15:0] o); localparam [7:0] K = 200; b #(.P(K + 8'd100)) x(); assign o = x.v; endmodule
