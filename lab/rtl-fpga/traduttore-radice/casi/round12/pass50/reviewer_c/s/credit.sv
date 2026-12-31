
module credit (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [3:0] c; wire s = v && c != 0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) c <= 4'd8; else c <= c - 4'(s) + 4'(d[0] && c < 8); assign y = {11'b0, s, c};
endmodule
