module credit #(parameter int unsigned C=5, localparam type cnt_t = logic [$clog2(C+1)-1:0])(input logic clk, rst_n, input logic v, output logic r, input logic cr, output logic ov, output cnt_t c);
  cnt_t q, d; always_comb begin d = q; unique case ({ov, cr}) 2'b10: d = q - 1; 2'b01: d = q + 1; default:; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= cnt_t'(C); else q <= d; assign r = q != 0; assign ov = v & r; assign c = q;
endmodule
