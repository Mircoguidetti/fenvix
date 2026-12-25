module os_initial_forever(input clk, input [7:0] a, output logic [7:0] n); initial begin n = 0; forever @(posedge clk) n = n + a; end endmodule
