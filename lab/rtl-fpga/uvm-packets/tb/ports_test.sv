// The host ports of pk_logic (hw_*, hr_*) against the memories read by name, which is what the simulation and the shell use.
// 3 agents with a transactor: build and run with ports_test.sh.
`timescale 1ns/1ps
module ports_test;
  bit clock = 0;
  logic hw_we = 0, hw_mmio = 0;  logic [1:0] hw_what = 0;  logic [13:0] hw_addr = 0;  logic [63:0] hw_data = 0;
  logic [7:0] hr_agent = 0;  logic [9:0] hr_addr = 0;  wire [63:0] hr_data;  wire [95:0] hr_head;
  int wrong = 0, seen = 0;
  pk_logic u (.clock, .reset(1'b1), .agents(8'd3), .cores(8'd1), .max_open(0), .window(0), .limit(0), .draining(0), .ack(0), .tile0('0),
    .mem_a_valid(0), .mem_a_corrupt(0), .mem_d_ready(0), .mmio_a_valid(0), .mmio_a_corrupt(0), .mmio_d_ready(0), .mem_a_opcode(0), .mem_a_param(0),
    .mem_a_size(0), .mmio_a_opcode(0), .mmio_a_param(0), .mmio_a_size(0), .mem_a_source(0), .mmio_a_source(0), .mem_a_address(0), .mmio_a_address(0),
    .mem_a_mask(0), .mmio_a_mask(0), .mem_a_data(0), .mmio_a_data(0), .hw_we, .hw_mmio, .hw_what, .hw_addr, .hw_data, .hr_agent, .hr_addr, .hr_data, .hr_head);
  function automatic logic [63:0] mix(int a); logic [63:0] x = 64'h9e3779b97f4a7c15 * 64'(a + 1); return x ^ x >> 29; endfunction
  function automatic logic [95:0] wide(int a); return {mix(a)[31:0], mix(a + 77777)}; endfunction
  task put(bit bus, int what, int addr, logic [63:0] data);
    hw_we = 1; hw_mmio = bus; hw_what = 2'(what); hw_addr = 14'(addr); hw_data = data; #5 clock = 1; #5 clock = 0; hw_we = 0;
  endtask
  task same(logic [159:0] got, logic [159:0] want, string what, int at);
    seen++;
    if (got !== want) begin wrong++; if (wrong < 9) $display("%s %0d: %h, by name %h", what, at, got, want); end
  endtask
  function automatic logic [71:0] word(bit bus, int b, int s);
    case ({bus, 3'(b)})
      0: return u.u_mem.b0.words[s];  1: return u.u_mem.b1.words[s];  2: return u.u_mem.b2.words[s];  3: return u.u_mem.b3.words[s];
      4: return u.u_mem.b4.words[s];  5: return u.u_mem.b5.words[s];  6: return u.u_mem.b6.words[s];  7: return u.u_mem.b7.words[s];
      8: return u.u_mmio.b0.words[s]; 9: return u.u_mmio.b1.words[s]; 10: return u.u_mmio.b2.words[s]; 11: return u.u_mmio.b3.words[s];
      12: return u.u_mmio.b4.words[s]; 13: return u.u_mmio.b5.words[s]; 14: return u.u_mmio.b6.words[s]; default: return u.u_mmio.b7.words[s];
    endcase
  endfunction
  function automatic logic [63:0] ram(int a);
    case (a % 8)
      0: return u.u_mem.b0.u_ram.ram[a/8];  1: return u.u_mem.b1.u_ram.ram[a/8];  2: return u.u_mem.b2.u_ram.ram[a/8];  3: return u.u_mem.b3.u_ram.ram[a/8];
      4: return u.u_mem.b4.u_ram.ram[a/8];  5: return u.u_mem.b5.u_ram.ram[a/8];  6: return u.u_mem.b6.u_ram.ram[a/8];  default: return u.u_mem.b7.u_ram.ram[a/8];
    endcase
  endfunction
  initial begin
    for (int s = 0; s < 64; s++) begin
      u.u_mem.head[s] = 88'(wide(s)); u.u_mmio.head[s] = 88'(wide(s + 100)); u.u_mem.event_q[s] = 38'(mix(s + 200)); u.u_mmio.event_q[s] = 38'(mix(s + 300));
      u.u_mem.b0.words[s] = 72'(wide(s + 400)); u.u_mem.b3.words[s] = 72'(wide(s + 500)); u.u_mem.b7.words[s] = 72'(wide(s + 600));
      u.u_mmio.b0.words[s] = 72'(wide(s + 700)); u.u_mmio.b5.words[s] = 72'(wide(s + 800));
    end
    for (int s = 0; s < 128; s++) begin u.t0.c_data[s] = mix(s + 900); u.t0.d_data[s] = mix(s + 1100); end
    for (int s = 0; s < 16; s++) begin u.t0.c_head[s] = 82'(wide(s + 1300)); u.t0.d_head[s] = 82'(wide(s + 1400)); end
    for (int a = 0; a < 16384; a++) put(0, 2, a, mix(a));
    for (int b = 0; b < 2; b++) for (int a = 0; a < 64; a++) begin put(b[0], 0, a, mix(a + 20000 + 100 * b)); put(b[0], 1, a, mix(a + 21000 + 100 * b)); end
    #1;
    for (int a = 0; a < 16384; a++) same(160'(ram(a)), 160'(mix(a)), "memory", a);
    for (int a = 0; a < 64; a++) begin
      same(160'(u.u_mem.ready_bits[a]), 160'(mix(a + 20000)), "stalls", a);      same(160'(u.u_mmio.ready_bits[a]), 160'(mix(a + 20100)), "mmio stalls", a);
      same(160'(u.u_mem.delay[a]), 160'(mix(a + 21000)[15:0]), "delays", a);     same(160'(u.u_mmio.delay[a]), 160'(mix(a + 21100)[15:0]), "mmio delays", a);
    end
    for (int b = 0; b < 2; b++) begin
      hr_agent = 8'(b);
      for (int a = 0; a < 512; a++) begin
        automatic logic [71:0] w = word(b[0], a % 8, a / 8);
        hr_addr = 10'(a); #1 same({hr_data, hr_head}, {w[63:0], w[71:64], b[0] ? u.u_mmio.head[a/8] : u.u_mem.head[a/8]}, "bus words", a);
        hr_addr = 10'(512 + a); #1 same(160'(hr_data), 160'(b[0] ? u.u_mmio.event_q[a/8] : u.u_mem.event_q[a/8]), "bus events", a);
      end
    end
    hr_agent = 2;
    for (int a = 0; a < 256; a++) begin
      hr_addr = 10'(a);
      #1 same({hr_data, hr_head}, {a < 128 ? u.t0.c_data[a] : u.t0.d_data[a - 128], 14'd0, a < 128 ? u.t0.c_head[a/8] : u.t0.d_head[a/8 - 16]}, "core", a);
    end
    $display("PORTS %0d reads compared, %0d wrong", seen, wrong);
    if (wrong == 0) $finish; else $fatal(1, "ports");
  end
endmodule
