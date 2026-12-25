module q03 #(parameter int D=5, W=9)(input logic clk, rst_n, push, pop, input logic [W-1:0] d, output logic [W-1:0] q, output logic full, empty, output logic [$clog2(D):0] lvl);
 logic [W-1:0] m [D]; logic [$clog2(D)-1:0] w, r; assign full = lvl == D; assign empty = lvl == 0; assign q = m[r];
 function automatic logic [$clog2(D)-1:0] inc(logic [$clog2(D)-1:0] p); return p == D-1 ? '0 : p + 1'b1; endfunction
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin w <= '0; r <= '0; lvl <= '0; end else begin if (push && !full) begin m[w] <= d; w <= inc(w); end if (pop && !empty) r <= inc(r); lvl <= lvl + (push && !full) - (pop && !empty); end
 assert property (@(posedge clk) disable iff (!rst_n) lvl <= D); endmodule