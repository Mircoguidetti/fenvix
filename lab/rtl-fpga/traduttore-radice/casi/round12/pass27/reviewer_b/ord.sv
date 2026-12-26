module o1(input clk, input [7:0] a, b, output logic [7:0] o, h);
logic [7:0] n;
function automatic logic [7:0] add(input logic [7:0] x); n = n + x; return n; endfunction
always @(posedge clk) begin o <= add(a); if (b[0]) o <= add(b); end
always_ff @(posedge clk) h <= n;
endmodule
module o2(input clk, input [7:0] a, b, output logic [7:0] o, h);
logic [7:0] n;
always @(posedge clk) begin n = n + a; o <= n; if (b[0]) n = n + b; end
always_ff @(posedge clk) h <= n;
endmodule
module o3(input clk, input [7:0] a, b, output logic [7:0] o, h);
logic [7:0] n;
task automatic add(input logic [7:0] x); n = n + x; endtask
always @(posedge clk) begin add(a); o <= n; if (b[0]) add(b); end
always_ff @(posedge clk) h <= n;
endmodule
module o4(input clk, input [7:0] a, b, output logic [7:0] o, h);
logic [7:0] n;
task automatic add(input logic [7:0] x); n = n + x; endtask
always @(posedge clk) add(a);
always_ff @(posedge clk) h <= n; assign o = n;
endmodule
module o5(input clk, input [7:0] a, b, output logic [7:0] o, h);
logic [7:0] n;
task automatic add(input logic [7:0] x); n = n + x; endtask
always @(posedge clk) begin add(a); add(b); end
always_ff @(posedge clk) h <= n; assign o = n;
endmodule
