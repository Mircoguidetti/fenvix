// param casez via genvar
module t(input [7:0] a, output [15:0] g, h); function automatic [3:0] f(input [3:0] m); casez (m) 4'b???1: f = 1; 4'b??1?: f = 2; default: f = 5; endcase endfunction for (genvar i = 0; i < 4; i++) begin assign g[4*i +: 4] = f(i); end assign h = 16'h1215; endmodule
