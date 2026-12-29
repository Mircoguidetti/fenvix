module t(input clk, input [7:0] d, input [1:0] op, output logic [7:0] a, b, output logic v);
 task automatic wr(input logic [7:0] x, input bit which); if (which) a <= x; else b <= x + 1; v <= 1'b1; endtask
 task swap; begin a <= b; b <= a; end endtask
 always_ff @(posedge clk) begin v <= 0; case (op) 0: wr(d, 1); 1: wr(d ^ a, 0); 2: swap; 3: begin swap(); wr(b, 0); end endcase end
endmodule
