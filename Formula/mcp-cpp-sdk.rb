class McpCppSdk < Formula
  desc "Model Context Protocol C++ SDK"
  homepage "https://github.com/yurirocha15/mcp-cpp-sdk"
  url "https://github.com/yurirocha15/mcp-cpp-sdk/releases/download/v0.4.0/mcp-cpp-sdk-0.4.0.tar.gz"
  sha256 "c5f231d7b96b393d6fef82316ecb4199487b6065ec648e4e3844ba0d71cdab77"
  license "Apache-2.0"

  bottle do
    root_url "https://ghcr.io/v2/yurirocha15/mcp-cpp-sdk"
    sha256 cellar: :any, arm64_sequoia: "d5ef60d44546ed4743d20d67e08686b504b934c8a2be8d6ce41da9e47853a169"
    sha256 cellar: :any, sequoia:       "e7ea5c1acc30374ea790b08d4274dc50eef127d72588f1e532ee7388f3603eca"
    sha256 cellar: :any, arm64_linux:   "1d9d12ccc0ee10eef5605f83bbd802aa394f806941016a85238cb7984e0ce9c1"
    sha256 cellar: :any, x86_64_linux:  "d4303be75eb4b5914a62bd15f23860a9be94ee7d54add52f2f3d13e934444018"
  end

  depends_on "cmake" => :build
  depends_on "googletest" => :build
  depends_on "ninja" => :build
  depends_on "boost"
  depends_on "nlohmann-json"
  depends_on "openssl@3"

  def install
    args = std_cmake_args + %w[
      -DMCP_CPP_SDK_BUILD_SHARED=ON
      -DMCP_CPP_SDK_BUILD_STATIC=ON
      -DBUILD_TESTING=ON
      -DBUILD_EXAMPLES=OFF
      -DBUILD_DOCS=OFF
    ]
    system "cmake", "-S", ".", "-B", "build", "-G", "Ninja", *args
    system "cmake", "--build", "build"
    system "ctest", "--test-dir", "build", "--output-on-failure"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 3.20)
      project(mcp_cpp_sdk_consumer LANGUAGES CXX)
      find_package(mcp-cpp-sdk CONFIG REQUIRED COMPONENTS shared static)
      add_executable(shared-consumer main.cpp)
      target_link_libraries(shared-consumer PRIVATE mcp::sdk_shared)
      add_executable(static-consumer main.cpp)
      target_link_libraries(static-consumer PRIVATE mcp::sdk_static)
    CMAKE
    (testpath/"main.cpp").write <<~CPP
      #include <mcp/mcp.hpp>
      int main() { return mcp::version().empty() ? 1 : 0; }
    CPP
    system "cmake", "-S", ".", "-B", "build", "-DCMAKE_PREFIX_PATH=#{prefix}"
    system "cmake", "--build", "build"
    system "./build/shared-consumer"
    system "./build/static-consumer"
  end
end
