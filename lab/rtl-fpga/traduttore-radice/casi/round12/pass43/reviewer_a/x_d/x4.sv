module x4(input clk, rst, input [7:0] req, input adv, output logic [7:0] gnt, output logic [2:0] id); // round robin
 logic [7:0] mask; wire [7:0] m = req & mask; wire [7:0] gm = m & (~m + 1), gu = req & -req; assign gnt = |m ? gm : gu;
 always_comb begin id='0; foreach (gnt[i]) if (gnt[i]) id |= 3'(i); end always_ff @(posedge clk) if (rst) mask <= '1; else if (adv && |req) mask <= ~((gnt - 1) | gnt); endmodule
