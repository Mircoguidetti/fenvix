module v7 (input clk, input rst, input [7:0] d, input v, output logic [7:0] o, output logic ov, output tri [7:0] pad, input oe);
 typedef enum logic [1:0] {IDLE, RUN, DONE} s_e; s_e s; logic [7:0] sh; int unsigned n; localparam string NAME = "abc"; localparam byte K [3] = '{"a", "b", "c"};
 always_ff @(posedge clk) begin : fsm ov <= '0; case (s) IDLE: if (v) begin s <= RUN; sh <= d; n <= 0; end RUN: begin sh <= {sh[6:0], sh[7] ^ K[n % 3][0]}; n++; if (n == 5) s <= DONE; end DONE: begin o <= sh; ov <= 1'b1; s <= IDLE; end endcase if (rst) begin s <= IDLE; n <= 0; end end : fsm
 assign pad = oe ? sh : 'z; initial $display("%s", NAME); endmodule
