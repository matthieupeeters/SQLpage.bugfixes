use percent_encoding::AsciiSet;
use pgrx::PostgresGucEnum;
use serde::{Deserialize, Deserializer, Serialize};

/// Settings read by the Handlebars helpers.
#[derive(Debug, Deserialize, Clone, PartialEq, Eq)]
pub struct AppConfig {
    /// Maximum size of uploaded files in bytes. The default is 5MiB (5 * 1024 * 1024 bytes)
    #[serde(default = "default_max_file_size")]
    pub max_uploaded_file_size: usize,

    /// Whether we should run in development or production mode. Used to determine
    /// whether to show error messages to the user.
    #[serde(default)]
    pub environment: DevOrProd,

    /// Serve the website from a sub path. For example, if you set this to `/sqlpage/`, the website will be
    /// served from `https://yourdomain.com/sqlpage/`. Defaults to `/`.
    #[serde(
        deserialize_with = "deserialize_site_prefix",
        default = "default_site_prefix"
    )]
    pub site_prefix: String,

    #[serde(default = "default_markdown_allow_dangerous_html")]
    pub markdown_allow_dangerous_html: bool,

    #[serde(default = "default_markdown_allow_dangerous_protocol")]
    pub markdown_allow_dangerous_protocol: bool,
}

impl Default for AppConfig {
    fn default() -> Self {
        Self {
            max_uploaded_file_size: default_max_file_size(),
            environment: DevOrProd::default(),
            site_prefix: default_site_prefix(),
            markdown_allow_dangerous_html: default_markdown_allow_dangerous_html(),
            markdown_allow_dangerous_protocol: default_markdown_allow_dangerous_protocol(),
        }
    }
}

fn deserialize_site_prefix<'de, D: Deserializer<'de>>(deserializer: D) -> Result<String, D::Error> {
    let prefix: String = Deserialize::deserialize(deserializer)?;
    Ok(normalize_site_prefix(prefix.as_str()))
}

/// We standardize the site prefix to always be stored with both leading and trailing slashes.
/// We also percent-encode special characters in the prefix, but allow it to contain slashes (to allow
/// hosting on a sub-sub-path).
pub(crate) fn normalize_site_prefix(prefix: &str) -> String {
    const TO_ENCODE: AsciiSet = percent_encoding::CONTROLS
        .add(b' ')
        .add(b'"')
        .add(b'#')
        .add(b'<')
        .add(b'>')
        .add(b'?');

    let prefix = prefix.trim_start_matches('/').trim_end_matches('/');
    if prefix.is_empty() {
        return default_site_prefix();
    }
    let encoded_prefix = percent_encoding::percent_encode(prefix.as_bytes(), &TO_ENCODE);

    let invalid_chars = ["%09", "%0A", "%0D"];

    std::iter::once("/")
        .chain(encoded_prefix.filter(|c| !invalid_chars.contains(c)))
        .chain(std::iter::once("/"))
        .collect::<String>()
}

#[test]
fn test_normalize_site_prefix() {
    assert_eq!(normalize_site_prefix(""), "/");
    assert_eq!(normalize_site_prefix("/"), "/");
    assert_eq!(normalize_site_prefix("a"), "/a/");
    assert_eq!(normalize_site_prefix("a/"), "/a/");
    assert_eq!(normalize_site_prefix("/a"), "/a/");
    assert_eq!(normalize_site_prefix("a/b"), "/a/b/");
    assert_eq!(normalize_site_prefix("a/b/"), "/a/b/");
    assert_eq!(normalize_site_prefix("a/b/c"), "/a/b/c/");
    assert_eq!(normalize_site_prefix("a b"), "/a%20b/");
    assert_eq!(normalize_site_prefix("a b/c"), "/a%20b/c/");
}

fn default_site_prefix() -> String {
    '/'.to_string()
}

fn default_max_file_size() -> usize {
    5 * 1024 * 1024
}

fn default_markdown_allow_dangerous_html() -> bool {
    false
}

fn default_markdown_allow_dangerous_protocol() -> bool {
    false
}

#[derive(Debug, Deserialize, Serialize, PartialEq, Clone, Copy, Eq, Default, PostgresGucEnum)]
#[serde(rename_all = "lowercase")]
pub enum DevOrProd {
    #[default]
    #[name = c"development"]
    Development,
    #[name = c"production"]
    Production,
}

impl DevOrProd {
    #[must_use]
    pub fn is_prod(self) -> bool {
        self == DevOrProd::Production
    }
}

#[cfg(test)]
pub mod tests {
    use super::AppConfig;

    #[must_use]
    pub fn test_config() -> AppConfig {
        AppConfig::default()
    }

    #[test]
    fn test_default_site_prefix() {
        assert_eq!(super::default_site_prefix(), "/".to_string());
    }

    #[test]
    fn deserializes_and_normalizes_site_prefix() {
        let config: AppConfig = serde_json::from_str(r#"{"site_prefix": "a b"}"#).unwrap();
        assert_eq!(config.site_prefix, "/a%20b/");
        assert_eq!(config.max_uploaded_file_size, 5 * 1024 * 1024);
    }
}
