module t(input clk, input rst, input push, input pop, input [11:0] d, output reg [11:0] q, output full, empty, output reg err);
 parameter N = 5; reg [11:0] st [N-1:0]; reg [2:0] sp; assign full = sp == N, empty = !sp;
 task do_push; input [11:0] x; begin if (full) err <= 1; else begin st[sp] <= x; sp <= sp + 1; end end endtask
 task do_pop; begin if (empty) err <= 1; else begin q <= st[sp-1]; sp <= sp - 1; end end endtask
 always @(posedge clk) if (rst) begin sp <= 0; err <= 0; q <= 0; end else begin err <= 0; case ({push,pop}) 2'b10: do_push(d); 2'b01: do_pop; 2'b11: if (empty) q <= d; else begin st[sp-1] <= d; q <= st[sp-1]; end endcase end
endmodule
