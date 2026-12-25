// top=t
module t(input clk, rst_n, input [7:0] d, input pop, output logic [7:0] q, output logic v); // 1-entry skid, comb ready loop through struct
 typedef struct packed {logic v; logic [7:0] d;} b_t; b_t m, s; logic rdy; assign rdy=!s.v; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {m,s}<='0; else begin if (pop|!m.v) begin if (s.v) begin m<=s; s.v<=0; end else m<='{v:d[7],d:d}; end else if (rdy & d[7]) s<='{1'b1,d}; end assign {v,q}=m; endmodule
