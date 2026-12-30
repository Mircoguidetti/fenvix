module i05 (input logic clk, rst, input logic [15:0] a, b, input logic [3:0] sel, input logic signed [5:0] e, output logic [10:0] g, output logic [23:0] mant, output logic [5:0] ne, output logic signed [15:0] w0, output logic [31:0] h, output logic [7:0] st, output logic [15:0] rot, output logic [15:0] rv, output logic [4:0] pc);
  reg signed [15:0] mem [0:15]; reg [7:0] cnt; wire [4:0] ea = a[14:10], eb = b[14:10]; wire signed [6:0] d = $signed({2'b0, ea}) - $signed({2'b0, eb}); integer i; reg [23:0] t; reg [4:0] sh;
  assign g = d < 0 ? {1'b1, b[9:0]} >> -d : {1'b1, a[9:0]} >>> d; 
  always @* begin t = {1'b1, a[9:0]} * {1'b1, b[9:0]}; sh = 0; for (i = 0; i < 24; i = i + 1) if (t[i]) sh = 23 - i; mant = t << sh; ne = e - sh + ($signed(e) > 3 ? 1 : -1); end
  always @(posedge clk) if (rst) begin cnt <= 0; st <= 8'h1; end else begin cnt <= cnt + (sel > 7) - (sel < 2); mem[sel] <= $signed(a) >>> cnt[1:0]; st <= {st[6:0], ^(st & 8'hB8)}; w0 <= mem[sel ^ 4'd1] - 16'sd3 * e; end
  assign h = {a, b} >> {sel, 1'b0} | {31'b0, |a} << sel; assign rot = {a, a} >> sel; genvar k; generate for (k = 0; k < 16; k = k + 1) begin : gr assign rv[k] = a[15 - k] ^ (k % 3 == 0 ? b[k] : 1'b0); end endgenerate
  assign pc = a[0] + a[1] + a[2] + a[3] + (a[7:4] > b[3:0]) + !b;
endmodule
