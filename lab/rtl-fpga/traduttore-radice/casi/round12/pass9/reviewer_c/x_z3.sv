module z3(input clk, rst_n, input [7:0] a, input [2:0] i, output logic [7:0] q, output logic [127:0] w, output logic [3:0] lg);
 localparam real F = 2.5; localparam int D = int'(F * 4); localparam string N = "abcd"; logic [31:0] nm = N; 
 always_ff @(posedge clk) begin q <= a / 8'(D) + nm[8*i[1:0] +: 8]; w <= {w[119:0], a} ^ {16{a}}; lg <= 4'($clog2(a)); if (^w === 1'bx) $display("x"); end
 initial if (D != 10) $fatal(1, "bad D"); 
 genvar g; generate if (D > 5) begin : big assert property (@(posedge clk) $stable(a) || !$isunknown(a)); end endgenerate
endmodule
