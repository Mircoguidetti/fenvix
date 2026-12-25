module xd2(input clk, input [1:0] i, input [7:0] a, b, output logic [19:0] y);
 logic [7:0] n[4]; always_ff @(posedge clk) n[i] <= a; wire [31:0] k = 32'(a == b) - 32'(n[i] > 8'd9); wire [11:0] h = k[31:20]; assign y = {b, h};
endmodule
