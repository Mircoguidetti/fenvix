module b08(input clk, input rst_n, input [3:0][15:0] a, input [1:0] m, output logic [3:0][15:0] q, output logic [15:0] o);
 // streaming ops, part selects neg range, enum fsm w/ next
 typedef enum logic [2:0] {IDLE = 3'd1, RUN = 3'd3, DRN = 3'd6} st_e; st_e s, n; logic [0:15] rv; logic [15:0] be; logic [4:0] c;
 always_comb begin n = s; case (s) IDLE: if (m[0]) n = RUN; RUN: if (c == 5'd17) n = DRN; DRN: n = n.first(); default: n = IDLE; endcase end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s <= IDLE; c <= 0; end else begin s <= n; c <= s == RUN ? c + 1 : '0; end
 assign rv = a[0]; assign be = {<<8{a[1]}}; assign q = {<<16{a}}; always_comb o = s inside {RUN, DRN} ? {rv[0:3], be[11:4], rv[12 +: 4]} : {<<{a[2]}};
endmodule
