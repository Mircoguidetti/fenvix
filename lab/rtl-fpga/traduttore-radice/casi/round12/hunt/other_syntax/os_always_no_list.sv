module os_always_no_list(input clk, input [7:0] a, output logic [7:0] n); always begin @(posedge clk); n = a; @(posedge clk); n = ~a; end endmodule
