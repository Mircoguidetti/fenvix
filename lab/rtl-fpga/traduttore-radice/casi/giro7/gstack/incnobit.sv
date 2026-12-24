module incnobit(input logic clk, input logic [2:0] i, input logic e, output logic [7:0] w, output logic [3:0] n);
  logic [3:0] m [0:4]; always_ff @(posedge clk) begin w[3:0]++; w[7:4]--; if (e) m[i]++; else m[i] += 3; n <= m[2]; end
endmodule
