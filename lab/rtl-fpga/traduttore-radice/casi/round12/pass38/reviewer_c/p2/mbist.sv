module mbist(input logic clk, rst_n, go, input logic se, input logic si, output logic so, output logic done, fail, input logic [3:0] fa, input logic fi);
  logic [7:0] mem [16]; logic [7:0] q; logic [4:0] a; logic [2:0] el; logic ph; logic [7:0] exp; logic cmp;
  logic we; logic [7:0] wd; assign we = ph ? (el==1||el==2||el==3||el==4) : el==0; assign wd = (el==1||el==3) ? 8'hff : 8'h00;
  assign exp = (el==2||el==4) ? 8'hff : 8'h00;
  always_ff @(posedge clk) begin if (we) mem[a[3:0]] <= wd ^ {7'h0, fi & a[3:0]==fa}; q <= mem[a[3:0]]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin a <= 0; el <= 7; ph <= 0; cmp <= 0; fail <= 0; end
   else if (se) {a, el, ph, cmp, fail} <= {a[3:0], el, ph, cmp, fail, si};
   else begin cmp <= !ph && el inside {[1:5]}; if (cmp && q != exp) fail <= 1; if (el==7) begin if (go) begin el <= 0; a <= 0; end end
     else if (el==0) begin a <= a+1; if (a==15) begin el <= 1; a <= 0; end end else begin ph <= ~ph; if (ph) begin if (el<3) begin a <= a + 1; if (a[3:0]==15) begin el <= el+1; a <= (el==2) ? 15 : 0; end end else begin a <= a - 1; if (a[3:0]==0) begin el <= el==5 ? 3'd7 : el+1; a <= 15; end end end end end
  assign so = fail; assign done = el==7;
endmodule
