// two resets, one synchronised, with register clear made of registers; counters across; negedge memory
module m4 (input clk, por_n, input sft, input [3:0] a, input [7:0] d, input we, output logic [7:0] q, output logic [5:0] c, output logic rs);
 logic [1:0] rr; always_ff @(posedge clk or negedge por_n) if (!por_n) rr <= 0; else rr <= {rr[0], 1'b1}; logic sr; always_ff @(posedge clk or negedge por_n) if (!por_n) sr <= 1; else sr <= sft; wire rst_n = rr[1] & ~sr; assign rs = rst_n;
 logic [7:0] m [16]; always_ff @(negedge clk) if (we) m[a] <= d; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q <= 8'hA5; c <= 0; end else begin q <= m[a]; if (&c[3:0]) c <= c + 6'd3; else c <= c + 1; end
endmodule
