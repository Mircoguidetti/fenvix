module h04 (input logic clk, input logic [1:0] op, input logic [7:0] a, output logic [7:0] y);
 always_ff @(posedge clk) case (op) inside 2'b0?: y <= a; [2'd2:2'd3]: y <= ~a; default: y <= 0; endcase
endmodule
