module y1a (input logic clk, input logic signed [3:0][7:0] w, output logic [31:0] t, output logic [7:0] y); always_ff @(posedge clk) begin y <= w[1]; t <= 32'(w); end endmodule
// parameter passing styles of a library: which notes?
module lb #(parameter int unsigned D = 8, parameter bit E = 1'b1, parameter logic [7:0] R = 8'hff, parameter real F = 1.0, parameter string T = "SRAM", parameter type K = logic [7:0], parameter int S = -1, parameter M = "FAST", parameter X = 16) (input logic clk, input K d, output K q); K r [D]; always_ff @(posedge clk) begin r[0] <= d; for (int i = 1; i < D; i++) r[i] <= r[i-1]; end assign q = E ? r[D-1] : (S < 0 ? K'(R) : K'(X)); endmodule
module y1b (input logic clk, input logic [7:0] d, output logic [7:0] q, p, s); lb #(.D(8), .E(1), .R(8'hff), .T("SRAM"), .S(-1), .M("FAST"), .X(16)) a (.clk, .d, .q); lb #(.D(3), .E(1'b0), .R('1), .T("FF")) b (.clk, .d, .q(p)); lb #(.D(2), .E(0), .R(255), .S(3), .X(32'd16)) c (.clk, .d, .q(s)); endmodule
module y1c (input logic clk, input logic [7:0] d, output logic [7:0] q); lb #(.D(8), .E(1'b1)) a (.clk, .d, .q); endmodule
module y1d (input logic clk, input logic [7:0] d, output logic [7:0] q); lb #(.D(4), .R(8'hff)) a (.clk, .d, .q); endmodule
module y1e (input logic clk, input logic [7:0] d, output logic [7:0] q); lb #(.D(4), .R('1)) a (.clk, .d, .q); endmodule
module y1f (input logic clk, input logic [7:0] d, output logic [7:0] q); lb #(.D(4), .S(-1)) a (.clk, .d, .q); endmodule
module y1g (input logic clk, input logic [7:0] d, output logic [7:0] q); lb #(.D(4), .X(16)) a (.clk, .d, .q); endmodule
module y1h (input logic clk, input logic [7:0] d, output logic [7:0] q); lb #(.D(4), .T("SRAM")) a (.clk, .d, .q); endmodule
