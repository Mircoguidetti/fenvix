module e10_struct_typ(input clk, input rst_n, input v, input [3:0] d, output logic [3:0] q); typedef struct packed { logic v; logic [3:0] d; } r_t; r_t r_q, r_d; always_comb begin r_d = r_q; if (v) begin r_d.v = 1; r_d.d = d; end end always_ff @(posedge clk or negedge rst_n) if (!rst_n) r_q <= '0; else r_q <= r_d; assign q = r_q.v ? r_q.d : '0;
endmodule
