# Install C# Language Server for code intelligence
#
# csharp-ls 0.29.0 and later target .NET 11, so they need the .NET 11 runtime to
# run and a .NET 11 SDK to install: the .NET 10 SDK cannot read the net11.0 tool
# layout and fails with "Settings file 'DotnetToolSettings.xml' was not found".
# Install the .NET 11 runtime side by side in /usr/share/dotnet so the image's
# default `dotnet` SDK is unchanged.
ARG DOTNET_RUNTIME_11_VERSION
RUN wget https://dot.net/v1/dotnet-install.sh -O dotnet-install.sh \
  && chmod +x dotnet-install.sh \
  && if [ -z "$DOTNET_RUNTIME_11_VERSION" ]; then \
       ./dotnet-install.sh --channel 11.0 --runtime dotnet --install-dir /usr/share/dotnet; \
     else \
       ./dotnet-install.sh --version $DOTNET_RUNTIME_11_VERSION --runtime dotnet --install-dir /usr/share/dotnet; \
     fi \
  && rm dotnet-install.sh

# Install directly to a shared location so appuser can access it.
# The .NET 11 SDK is only needed to install csharp-ls, so it goes in its own
# directory and is removed in the same layer to keep it out of the image.
ARG DOTNET_SDK_11_VERSION
ARG CSHARP_LS_VERSION=0.22.0
RUN wget https://dot.net/v1/dotnet-install.sh -O dotnet-install.sh \
  && chmod +x dotnet-install.sh \
  && if [ -z "$DOTNET_SDK_11_VERSION" ]; then \
       ./dotnet-install.sh --channel 11.0 --install-dir /usr/share/dotnet-sdk-11; \
     else \
       ./dotnet-install.sh --version $DOTNET_SDK_11_VERSION --install-dir /usr/share/dotnet-sdk-11; \
     fi \
  && rm dotnet-install.sh \
  && DOTNET_ROOT=/usr/share/dotnet-sdk-11 /usr/share/dotnet-sdk-11/dotnet tool install csharp-ls --tool-path /usr/local/bin --version ${CSHARP_LS_VERSION} \
  && rm -rf /usr/share/dotnet-sdk-11

# Write LSP config fragment for C#
RUN mkdir -p /etc/copilot/lsp-config.d && \
    echo '{ "lspServers": { "csharp": { "command": "csharp-ls", "args": [], "fileExtensions": { ".cs": "csharp", ".csx": "csharp" } } } }' \
    > /etc/copilot/lsp-config.d/csharp.json
